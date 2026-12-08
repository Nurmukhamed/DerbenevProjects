Lx0000:		movlw  0x00	; 2002-1227
		movwf  PCLATH
		goto   L0x0003
L0x0003:	goto   0x0183
		addlw  0xff
		goto   L0x04B9
		retlw 0x00
		goto   L0x04BE
		goto   L0x04C3
		retlw 0x00
		goto   L0x0529
		retlw 0x00
		goto   L0x0594
		goto   L0x05B8
		retlw 0x00
		goto   L0x0522
		retlw 0x00
		goto   L0x058E
		goto   L0x05F9
		goto   0x06DB
		goto   L0x0529
		retlw 0x00
		goto   0x0592
		goto   0x0694
		goto   0x0717
		goto   L0x0529
		retlw 0x00
		goto   0x058C
		goto   0x065C
		goto   0x06DB
		goto   0x075D
		retlw 0x00
		goto   0x0771
		goto   0x079E
		goto   0x078D
L0x0023:	addwf  PCL,f
		goto   0x0281
		goto   0x02A5
		goto   0x02BD
		goto   0x02E7
		goto   0x02EB
		goto   0x0297
		goto   0x0299
		goto   0x0295
		goto   0x02C7
		goto   0x0293
		goto   0x0268
		goto   0x02C2
		goto   0x027A
		goto   0x0285
L0x0032:	goto   0x02EF
L0x0033:	addwf  PCL,f
		bcf    0x72,0x7
		goto   0x0187
		goto   0x0187
		goto   0x0187
		goto   0x0187
L0x0039:	goto   0x0187
		goto   0x0187
		goto   0x0187
		goto   0x0187
		goto   0x0187
		goto   0x0268
		goto   0x0187
L0x0040:	goto   0x0443
L0x0041:	goto   0x0187
		goto   0x0187
		goto   0x0187
L0x0044:	btfss  0x70,0x0
		retlw 0x00
		bcf    0x2E,0x7
L0x0047:	bcf    0x2D,0x0
L0x0048:	call   0x00F8
		movlw  0x14
		call   0x0176
L0x004B:	clrf   0x17
		clrf   0x1D
L0x004D:	movlw  0xCF
L0x004E:	option
L0x004F:	clrf   PORTA
		clrf   PORTB
		clrf   PORTC
		clrf   PORTD
L0x0053:	clrf   PORTE
		clrf   0x15
L0x0055:	clrf   0x1B
		movlw  0x04
		movwf  0x12
L0x0058:	clrf   0x11
		movlw  0x14
L0x005A:	call   0x0176
		bsf    STATUS,RP0
L0x005C:	movlw  0x20
		movwf PORTA
		clrf   PORTB
L0x005F:	clrf   PORTC
L0x0060:	clrf   PORTD
		clrf   PORTE
		movlw  0x07
		movwf  0x1F
L0x0064:	clrf   0x12
L0x0065:	bcf    STATUS,RP0
		bcf    0x70,0x0
		bcf    0x2E,0x7
L0x0068:	movlw  0xC0
L0x0069:	goto   0x00BD
L0x006A:	movlw  0x20
		movwf FSR
		clrf   INDF
		incf   FSR,f
L0x006E:	btfss  FSR,0x7
		goto   0x006C
L0x0070:	movlw  0xA0
		movwf  FSR
L0x0072:	clrf   INDF
		incfsz FSR,f
		goto   0x0072
		movlw  0x6F
L0x0076:	movwf  0x2F
		movlw  0xA8
		movwf  0x30
		retlw 0x00
L0x007A:	movlw  0xFC
L0x007B:	movwf  0x4D
		movlw  0x00
		movwf  0x4C
L0x007E:	movlw  0x02
		call   0x0106
		movf   0x26,W
		xorlw  0x55
		btfss  STATUS,Z
		retlw 0x00
		movf   0x27,W
		xorlw  0xAA
		btfss  STATUS,Z
		retlw 0x00
		bsf    0x72,0x4
		movlw  0x04
		movwf  0x4C
		movlw  0x04
		call   0x0106
L0x008D:	movf   0x26,W
		iorwf  0x27,W
		btfsc  STATUS,Z
L0x0090:	retlw 0x00
L0x0091:	movf   0x26,W
L0x0092:	xorwf  0x28,W
L0x0093:	btfss  STATUS,Z
		retlw 0x00
		movf   0x27,W
L0x0096:	xorwf  0x29,W
		btfsc  STATUS,Z
L0x0098:	bcf    0x72,0x4
L0x0099:	retlw 0x00
L0x009A:	addlw  0x04
		movwf  0x37
L0x009C:	movf   0x33,W
L0x009D:	xorwf  0x34,W
		movwf  0x38
		swapf  0x38,W
		xorwf  0x38
		rrf    0x38,W
L0x00A2:	xorwf  0x38
		movlw  0x80
		btfsc  0x38,0x0
		xorwf  0x32
		btfsc  0x38,0x2
L0x00A7:	xorwf  0x32
		bsf    PORTA,0x4
L0x00A9:	btfss  PORTA,0x4
L0x00AA:	goto   0x00A9
		btfss  PORTA,0x4
L0x00AC:	goto   0x00A9
		btfss  PORTA,0x4
		goto   0x00A9
L0x00AF:	btfss  0x32,0x4
L0x00B0:	goto   0x00B4
		nop
		bsf    PORTA,0x4
		goto   0x00B6
L0x00B4:	bcf    PORTA,0x4
		goto   0x00B6
L0x00B6:	rrf    0x34,f
		rrf    0x33,f
L0x00B8:	rrf    0x32,f
L0x00B9:	decfsz 0x37,f
		goto   0x00AF
		goto   0x00BC
L0x00BC:	retlw 0x00
L0x00BD:	movwf  0x33
		movwf  0x44
		clrf   0x34
		movlw  0x60
		movwf  0x32
		movlw  0x08
		call   0x009A
L0x00C4:	bsf    PORTA,0x4
		goto   0x00C6
L0x00C6:	goto   0x00C7
L0x00C7:	goto   0x00C8
L0x00C8:	goto   0x00C9
L0x00C9:	goto   0x00CA
L0x00CA:	goto   0x00CB
L0x00CB:	goto   0x00CC
L0x00CC:	movlw  0x04
L0x00CD:	movwf  0x37
		clrf   0x77
L0x00CF:	bcf    STATUS,C
		btfsc  PORTA,0x4
		bsf    STATUS,C
		rlf    0x77,f
		nop
		goto   0x00D5
L0x00D5:	goto   0x00D6
L0x00D6:	decfsz 0x37,f
L0x00D7:	goto   0x00CF
		bcf    PORTA,0x4
		retlw 0x00
L0x00DA:	movlw  0x20
		movwf  0x32
		movf   0x30,W
L0x00DD:	movwf  0x33
		movlw  0x00
		goto   0x00E5
L0x00E0:	movlw  0x20
		movwf  0x32
		movf   0x2F,W
		movwf  0x33
		movlw  0x01
		movwf  0x34
		movlw  0x10
		call   0x009A
L0x00E8:	bsf    PORTA,0x4
		clrf   0x32
		clrf   0x33
		movlw  0x03
		movwf  0x34
L0x00ED:	clrwdt
L0x00EE:	btfss  PORTA,0x4
L0x00EF:	goto   0x00F6
		decfsz 0x32,f
L0x00F1:	goto   0x00EE
		decfsz 0x33,f
		goto   0x00EE
L0x00F4:	decfsz 0x34,f
		goto   0x00EE
L0x00F6:	bcf    PORTA,0x4
		retlw 0x00
L0x00F8:	movlw  0x40
L0x00F9:	movwf  0x32
		movf   0x2D,W
		movwf  0x33
		movf   0x2E,W
L0x00FD:	movwf  0x34
		movlw  0x10
		call   0x009A
		bcf    PORTA,0x4
		movlw  0xEE
L0x0102:	addlw  0x01
		btfss  STATUS,C
		goto   0x0102
		retlw 0x00
L0x0106:	call   0x0137
L0x0107:	call   0x014C
		movlw  0xA1
		call   0x0159
L0x010A:	movlw  0x26
		movwf FSR
L0x010C:	movlw  0x08
		movwf  0x33
L0x010E:	bsf    PORTA,0x4
L0x010F:	nop
L0x0110:	bsf    PORTA,0x5
		bcf    STATUS,C
L0x0112:	btfsc  PORTA,0x4
L0x0113:	bsf    STATUS,C
		bcf    PORTA,0x5
L0x0115:	rlf    INDF,f
		decfsz 0x33,f
L0x0117:	goto   0x010E
		decf   0x34,f
		btfsc  STATUS,Z
		goto   0x0122
		bcf    PORTA,0x4
		bsf    PORTA,0x5
		goto   0x011E
L0x011E:	nop
		bcf    PORTA,0x5
		incf   FSR,f
		goto   0x010C
L0x0122:	bsf    PORTA,0x4
L0x0123:	nop
L0x0124:	bsf    PORTA,0x5
		goto   0x0126
L0x0126:	nop
L0x0127:	bcf    PORTA,0x5
		call   0x0153
		goto   0x0142
L0x012A:	call   0x0137
		call   0x014C
		movlw  0x20
		movwf  FSR
		movf   INDF,W
		call   0x0162
		incf   FSR,f
L0x0131:	decfsz 0x34,f
		goto   0x12E
		call   0x0153
L0x0134:	call   0x0142
		movlw  0x05
L0x0136:	goto   0x0176
		movwf  0x34
L0x0138:	bsf    PORTA,0x4
L0x0139:	btfss  PORTA,0x4
		goto   0x0139
		bcf    PORTA,0x5
		bsf    STATUS,RP0
		bcf    PORTA,0x5
L0x013E:	bcf    STATUS,RP0
		movf   FSR,W
		movwf  0x36
		retlw 0x00
L0x0142:	bsf    PORTA,0x4
		movf   0x36,W
		movwf FSR
L0x0145:	btfsc  PORTA,0x4
		goto   0x0145
		bcf    PORTA,0x4
L0x0148:	bsf    STATUS,RP0
		bsf    PORTA,0x5
L0x014A:	bcf    STATUS,RP0
L0x014B:	retlw 0x00
L0x014C:	movlw  0xA0
		call   0x0159
		movf   0x4D,W
		andlw  0x7F
L0x0150:	call   0x0162
L0x0151:	movf   0x4C,W
L0x0152:	goto   0x0162
L0x0153:	bcf    PORTA,0x4
		bsf    PORTA,0x5
		goto   0x0156
L0x0156:	nop
L0x0157:	bsf    PORTA,0x4
		retlw 0x00
L0x0159:	bsf    PORTA,0x4
		nop
L0x015B:	bsf    PORTA,0x5
		goto   0x015D
L0x015D:	goto   0x015E
L0x015E:	bcf    PORTA,0x4
L0x015F:	goto   0x0160
L0x0160:	nop
		bcf    PORTA,0x5
L0x0162:	movwf  0x32
L0x0163:	movlw  0x08
L0x0164:	movwf  0x33
L0x0165:	bcf    PORTA,0x4
		btfsc  0x32,0x7
L0x0167:	bsf    PORTA,0x4
L0x0168:	nop
L0x0169:	bsf    PORTA,0x5
		rlf    0x32
L0x016B:	goto   0x016C
L0x016C:	bcf    PORTA,0x5
L0x016D:	decfsz 0x33
		goto   0x0165
		bsf    PORTA,0x4
L0x0170:	nop
		bsf    PORTA,0x5
		nop
L0x0173:	goto   0x0174
L0x0174:	bcf    PORTA,0x5
		retlw 0x00
L0x0176:	movwf  0x38
		movlw  0xC8
		movwf  0x37
L0x0179:	nop
L0x017A:	decfsz 0x37,f
		goto   0x0179
		movlw  0x0C
		movwf  0x37
L0x017E:	decfsz 0x37
L0x017F:	goto   0x017E
		decfsz 0x38,f
		goto   0x0179
		retlw 0x00
L0x0183:	call   0x004B
		call   0x006A
		call   0x007A
		goto   0x01B4
L0x0187:	clrwdt
L0x0188:	btfsc  0x72,0x0
L0x0189:	goto   0x03B0
L0x018A:	btfsc  PORTA,0x5
		goto   0x018A
L0x018C:	movlw  0x31
		movwf  0x10
		btfsc  0x76,0x4
L0x018F:	clrf   0x10
		clrf   0xE
L0x0191:	clrf   0xF
L0x0192:	bcf    PIR1,TMR1IF
		bsf    PORTE,0x1
L0x0194:	clrwdt
		btfsc  PORTA,0x5
		goto   0x019B
		btfss  PIR1,TMR1IF
		goto   0x0194
		call   0x0044
		goto   0x018F
L0x019B:	btfss  0x70,0x1
		goto   0x01A1
		goto   0x01B1
L0x019E:	btfss  PORTA,0x5
L0x019F:	goto   0x019E
		bsf    PORTE,0x1
L0x01A1:	btfsc  0x20,0x0
		bcf    PORTE,0x1
		bcf    STATUS,C
		rrf    0x22,f
L0x01A5:	rrf    0x21,f
		rrf    0x20,f
L0x01A7:	btfsc  PORTA,0x5
L0x01A8:	goto   0x01A7
L0x01A9:	movf   0x20,W
		iorwf  0x21,W
		iorwf  0x22,W
L0x01AC:	btfss  STATUS,Z
		goto   0x019E
L0x01AE:	btfss  PORTA,0x5
		goto   0x01AE
		bsf    PORTE,0x1
L0x01B1:	btfsc  PORTA,0x5
L0x01B2:	goto   0x01B1
		bcf    PORTE,0x1
L0x01B4:	clrf   0x26
		clrf   0x27
		clrf   0x28
		movlw  0x1A
		movwf  0x37
L0x01B9:	movlw  0x31
L0x01BA:	movwf  0x10
		btfss  0x25,0x5
		btfsc  0x76,0x4
L0x01BD:	clrf   0x10
		movlw  0x06
		movwf  0x39
L0x01C0:	clrf   0xE
		clrf   0xF
		bcf    PIR1,TMR1IF
L0x01C3:	clrwdt
		btfsc  PORTA,0x5
		goto   0x01D5
		btfss  PIR1,TMR1IF
		goto   0x01C3
		btfsc  0x70,0x2
		goto   0x01D1
L0x01CA:	btfss  0x72,0x4
		goto   0x01D1
		movlw  0x00
		call   0x00BD
		btfss  0x77,0x1
		goto   0x01C0
		goto   0x0363
L0x01D1:	decfsz 0x39,f
		goto   0x01C0
		call   0x0044
		goto   0x01BD
L0x01D5:	clrf   0x32
L0x01D6:	bsf    PORTE,0x1
		goto   0x01D8
L0x01D8:	goto   0x01D9
L0x01D9:	goto   0x01DA
L0x01DA:	goto   0x01DB
L0x01DB:	btfsc  0x32,0x0
L0x01DC:	goto   0x01F5
		rlf    0x26,f
L0x01DE:	rlf    0x27,f
L0x01DF:	rlf    0x28,f
		rlf    0x29,f
		bcf    0x26,0x0
L0x01E2:	btfss  PORTA,0x5
		bsf    0x26,0x0
		bcf    PORTE,0x1
L0x01E5:	goto   0x01E6
L0x01E6:	goto   0x01E7
L0x01E7:	goto   0x01E8
L0x01E8:	goto   0x01E9
L0x01E9:	nop
		clrf   0x32
		btfsc  0x26,0x0
		incf   0x32,f
		btfss  PORTA,0x5
		incf   0x32,f
		decfsz 0x37,f
		goto   0x01D6
		clrwdt
L0x01F2:	btfsc  PORTA,0x5
L0x01F3:	goto   0x01F2
L0x01F4:	goto   0x01B4
L0x01F5:	bcf    PORTE,0x1
		rrf    0x29,f
		rrf    0x28,f
		rrf    0x27,f
		rrf    0x26,f
		btfsc  0x70,0x2
		goto   0x0204
		movf   0x28,W
		iorwf  0x27,f
		btfss  STATUS,Z
		goto   0x01F2
L0x0200:	movf   0x26,W
		xorlw  0x55
		btfss  STATUS,Z
		goto   0x01F2
L0x0204:	btfss  0x26,0x0
		goto   0x0222
L0x0206:	bsf    0x70,0x3
L0x0207:	bcf    0x70,0x1
		movf   0x26,W
		movwf  0x20
L0x020A:	movf   0x27,W
		movwf  0x21
		movf   0x28,W
		movwf  0x22
L0x020E:	rrf    0x26,W
		andlw  0x0F
		movwf  0x32
		rlf    0x26,f
		rlf    0x27,f
		rlf    0x28,f
		rlf    0x26,f
		rlf    0x27,f
		rlf    0x28,f
		rlf    0x26,f
		rlf    0x27,f
		rlf    0x28,f
		rlf    0x26,f
		movlw  0x07
		andwf  0x26,f
		clrf   0x25
		btfsc  0x76,0x5
		goto   0x0424
		movf   0x32,W
		goto   0x0023
L0x0222:	bcf    0x70,0x3
L0x0223:	bcf    0x70,0x1
		clrf   0x25
		btfsc  0x76,0x5
		goto   0x045F
		btfsc  0x76,0x0
		goto   0x0187
		btfsc  0x76,0x4
		goto   0x02F6
L0x022B:	rrf    0x28,W
		movwf  0x25
		rrf    0x27,W
		xorlw  0xFF
L0x022F:	movwf  0x24
		rrf    0x26,W
		xorlw  0xFF
		movwf  0x23
		btfsc  0x70,0x5
		goto   0x0239
		btfsc  0x70,0x0
		goto   0x024C
		call   0x00DA
L0x0238:	call   0x00E0
L0x0239:	movlw  0x03
		btfsc  0x72,0x0
		movlw  0x01
		call   0x00BD
		movlw  0x01
		movwf  0x43
		swapf  0x3D,W
		andlw  0x07
		btfsc  STATUS,Z
L0x0242:	goto   0x0248
L0x0243:	movwf  0x32
		bsf    STATUS,C
		rlf    0x43,f
L0x0246:	decfsz 0x32,f
		goto   0x244
L0x0248:	movlw  0x00
		call   0x0262
L0x024A:	clrf   PCLATH
		bsf    0x70,0x0
L0x024C:	btfsc  0x70,0x5
L0x024D:	goto   0x0258
L0x024E:	btfsc  0x25,0x6
		goto   0x0258
L0x0250:	incf   0x2A,f
L0x0251:	btfsc  STATUS,Z
		incf   0x2B,f
		btfsc  STATUS,Z
		incf   0x2C,f
L0x0255:	movlw  0x01
		call   0x0262
		clrf   PCLATH
L0x0258:	bcf    0x70,0x5
		movlw  0x04
		btfsc  0x76,0x2
		movlw  0x02
		btfsc  0x76,0x1
		movlw  0x03
L0x025E:	call   0x0262
		clrf   PCLATH
		clrf   0x22
		goto   0x0187
L0x0262:	btfsc  0x3F,0x6
		bsf    PCLATH,0x3
		btfsc  0x3F,0x7
		bsf    PCLATH,0x4
		addwf  0x40,W
		movwf  PCL
L0x0268:	call   0x004B
		call   0x006A
		call   0x007A
L0x026B:	call   0x04FB
		bsf    0x70,0x2                      
		bsf    0x70,0x3
		movlw  0x55
		movwf  0x20
		movlw  0x18
		movwf  PCLATH
		call   0x07FD
		clrf   PCLATH
		btfsc  0x71,0x1
		iorlw  0x80
		movwf  0x21
		movlw  0x01
		movwf  0x76
		goto   0x0187
L0x027A:	bcf    0x70,0x2
L0x027B:	call   0x0044
L0x027C:	movlw  0x01
		movwf  0x76
		btfss  0x72,0x0
		goto   0x0187
L0x0280:	goto   0x03EB
L0x0281:	call   0x0044
L0x0282:	movlw  0x01
		movwf  0x76
L0x0284:	goto   0x0187
L0x0285:	btfsc  0x72,0x0
		goto   0x0421
		bsf    0x72,0x1
		bsf    0x72,0x7
L0x0289:	bcf    0x72,0x3
		btfsc  0x27,0x0
		bsf    0x72,0x3
L0x028C:	movlw  0xFF
		movwf  0x52
		movlw  0x00
		movwf  0x4E
		clrf   0x4F
		movlw  0x20
L0x0292:	goto   0x029A
L0x0293:	movlw  0x10
		goto   0x029A
L0x0295:	movlw  0x08
		goto   0x029A
L0x0297:	movlw  0x04
		goto   0x029A
L0x0299:	movlw  0x02
L0x029A:	movwf  0x76
		bsf    0x70,0x5
L0x029C:	movf   0x27,W
		movwf  0x2A
		movf   0x28,W
		movwf  0x2B
L0x02A0:	movf   0x26,W
		movwf  0x2C
		btfss  0x72,0x0
L0x02A3:	goto   0x0187
		goto   0x0383
L0x02A5:	movf   0x27,W
		andlw  0x3F
		movwf  0x3E
		xorlw  0x3F
		movlw  0x01
L0x02AA:	btfsc  STATUS,Z
		goto   0x02B1
L0x02AC:	movlw  0x1F
		movwf  PCLATH
		movf   0x3E,W
		call   0x07BC
L0x02B0:	clrf   PCLATH
L0x02B1:	movwf  0x3F                          
L0x02B2:	andlw  0x3F
		movwf  0x40
		addwf  0x40,W
		addwf  0x40,f
L0x02B6:	addwf  0x40,f
L0x02B7:	bcf    0x70,0x7
		btfsc  0x27,0x7
		bsf    0x70,0x7
		movlw  0x01
		movwf  0x76
		goto   0x0187
L0x02BD:	movf   0x27,W
L0x02BE:	movwf  0x3A
		movf   0x28,W
		movwf  0x3B
		goto   0x0187
L0x02C2:	movf   0x27,W
L0x02C3:	movwf  0x3C
		movf   0x28,W
		movwf  0x3D
		goto   0x0187
L0x02C7:	movf   0x26,f
L0x02C8:	btfss  STATUS,Z
L0x02C9:	goto   0x02D2
		clrf   0x41
L0x02CB:	clrf   0x42
L0x02CC:	bsf    STATUS,C
		rlf    0x41,f
L0x02CE:	rlf    0x42,f
		decfsz 0x27,f
L0x02D0:	goto   0x02CC
		goto   0x0187
L0x02D2:	decfsz 0x26,f
		goto   0x02D9
		movf   0x27,W
		movwf  0x4A
		movf   0x28,W
		movwf  0x4B
		goto   0x0187
L0x02D9:	decfsz 0x26,f
		goto   0x02E0
		movf   0x27,W
		movwf  0x46
		movf   0x28,W
		movwf  0x47
L0x02DF:	goto   0x0187
L0x02E0:	decfsz 0x26,f
L0x02E1:	goto   0x0187
		movf   0x27,W
		movwf  0x48
L0x02E4:	movf   0x28,W
		movwf  0x49
		goto   0x0187
		movf   0x27,W
		movwf  0x2F
		call   0x00E0
L0x02EA:	goto   0x0187
L0x02EB:	movf   0x27,W
		movwf  0x30
		call   0x00DA
		goto   0x0187
L0x02EF:	movf   0x44,W
		andlw  0x7F
L0x02F1:	iorlw  0x40
		call   0x00BD
		movf   0x77,W
		movwf  0x21
		goto   0x0187
L0x02F6:	bsf    0x70,0x0
L0x02F7:	rrf    0x28,f
		rrf    0x27,f
		rrf    0x26,f
L0x02FA:	btfsc  0x26,0x7
		goto   0x0305
L0x02FC:	btfsc  0x26,0x3
		bsf    STATUS,RP0
		movlw  0x20
L0x02FF:	movwf  PORTA
		clrf   PORTB
		clrf   PORTC
		clrf   PORTD
L0x0303:	clrf   PORTE
		bcf    STATUS,RP0
L0x0305:	movf   0x26,W
		andlw  0x07
		btfss  0x26,0x3
		addlw  0x05
		btfsc  0x26,0x3
		addlw  0x85
		movwf  FSR
L0x030C:	movf   0x27,W
		movwf  INDF
		clrf   0x20
		clrf   0x21
		movf   0x28,W
L0x0311:	movwf  0x37
		btfsc  STATUS,Z
		goto   0x0319
		bsf    STATUS,C
L0x0315:	rlf    0x20,f
		rlf    0x21,f
		decfsz 0x37,f
		goto   0x0315
L0x0319:	btfsc  0x26,0x7
		goto   0x0320
		movf   0x20,W
		movwf  0x2D
		movf   0x21,W
L0x031E:	movwf  0x2E
L0x031F:	goto   0x0324
L0x0320:	movf   0x20,W
L0x0321:	iorwf  0x2D,f
		movf   0x21,W
		iorwf  0x2E,f
L0x0324:	bcf    0x2E,0x7
		btfsc  0x26,0x6
		bsf    0x2E,0x7
L0x0327:	call   0x00F8
L0x0328:	swapf  0x26,W
L0x0329:	andlw  0x03
		call   0x00BD
L0x032B:	movf   0x77,W
		movwf  0x20
		clrf   0x21
L0x032E:	clrf   0x22
		goto   0x0187
L0x0330:	movf   0x3A,W
		movwf  0x32
		goto   0x0337
L0x0333:	goto   0x0334
L0x0334:	goto   0x0335
L0x0335:	goto   0x0336
L0x0336:	nop
L0x0337:	nop
		decfsz 0x32,f
		goto   0x0333
		retlw 0x00
L0x033B:	movf   0x41,W
		andwf  0x20
		movf   0x42,W
L0x033E:	andwf  0x21,f
L0x033F:	movf   0x23,W
L0x0340:	xorwf  0x20,W
		andwf  0x41,W
L0x0342:	movwf  0x32
		movf   0x24,W
		xorwf  0x21,W
		andwf  0x42,W
		iorwf  0x32,f
		retlw 0x00
L0x0348:	movf   0x41,W
L0x0349:	xorwf  0x20,f
		movf   0x42,W
		xorwf  0x21
		retlw 0x00
L0x034D:	movwf  0x32
		call   0x0354
		movf   0x32,W
L0x0350:	addwf  0x4E,f
		btfsc  STATUS,C
L0x0352:	incf   0x4F,f
L0x0353:	return
L0x0354:	movf   0x4E,W
		movwf  0x4C
		movf   0x4F,W
		iorlw  0xFC
		movwf  0x4D
		retlw 0x00
L0x035A:	addwf  0x50
		btfsc  STATUS,C
		incf   0x51,f
		return
		movf   0x50,W
		movwf  0x4C
		movf   0x51,W
L0x0361:	movwf  0x4D
		retlw 0x00
L0x0363:	movlw  0x11
		movwf  0x72
L0x0365:	clrf   0x73
		movlw  0x26
L0x0367:	movwf  0x4E
L0x0368:	clrf   0x4F
		movlw  0x02
		call   0x034D
		call   0x0106
L0x036C:	movf   0x26,W
		xorlw  0xAC
		movwf  0x56
L0x036F:	movf   0x27,W
L0x0370:	xorlw  0x72
		movwf  0x57
		movlw  0x02
		movwf  0x4E
		clrf   0x4F
		movlw  0x02
		call   0x034D
L0x0377:	call   0x0106
		movf   0x26,W
		movwf  0x74
		movf   0x27,W
		movwf  0x75
L0x037C:	movlw  0x30
		movwf  0x4E
		clrf   0x4F
L0x037F:	movlw  0x04
		call   0x034D
		call   0x0106
		goto   0x0206
L0x0383:	clrwdt
L0x0384:	movlw  0x04
		call   0x034D
L0x0386:	call   0x0106
		movf   0x26,W
		movwf  0x52
		movf   0x27,W
		movwf  0x53
		movf   0x28,W
L0x038C:	andwf  0x29,W
L0x038D:	xorlw  0xFF
		btfsc  STATUS,Z
L0x038F:	goto   0x0396
		bcf    0x72,0x2
L0x0391:	movf   0x28,W
		movwf  0x50
		movf   0x29,W
L0x0394:	movwf  0x51
		goto   0x039E
L0x0396:	bsf    0x72,0x2
		movf   0x4E,W
		movwf  0x50
L0x0399:	movf   0x4F,W
		iorlw  0xFC
		movwf  0x51
L0x039C:	movlw  0x04
		call   0x0350
L0x039E:	call   0x035E
L0x039F:	movlw  0x02
		btfss  0x72,0x2
		call   0x035A
		call   0x0106
		movf   0x56,W
		xorwf  0x26,f
L0x03A5:	movf   0x57,W
		xorwf  0x27,f
L0x03A7:	movf   0x26,W
		movwf  0x54
		movf   0x27,W
		movwf  0x55
L0x03AB:	clrf   0x28
		rlf    0x26,f
L0x03AD:	rlf    0x27,f
		rlf    0x28,f
		goto   0x0222
L0x03B0:	btfsc  0x70,0x3
		goto   0x037F
		btfsc  0x76,0x1
		goto   0x03D8
		btfss  0x76,0x2
		goto   0x03DA
L0x03B6:	btfss  0x73,0x0
		goto   0x03CD
		movf   0x20,W
		xorwf  0x54,W
		movwf  0x32
		movf   0x20,W
		xorwf  0x41,W
		xorwf  0x4A,W
		andwf  0x32,W
		andwf  0x48,W
		btfss  STATUS,Z
L0x03C1:	goto   0x03E3
		movf   0x21,W
		xorwf  0x55,W
		movwf  0x32
		movf   0x21,W
		xorwf  0x42,W
L0x03C7:	xorwf  0x4B,W
		andwf  0x32,W
		andwf  0x49,W
		btfss  STATUS,Z
L0x03CB:	goto   0x03E3
		goto   0x03DA
L0x03CD:	movf   0x20,W
L0x03CE:	xorwf  0x54,W
		andwf  0x46,W
		btfss  STATUS,Z
		goto   0x03E3
		movf   0x21,W
		xorwf  0x55,W
		andwf  0x47,W
		btfss  STATUS,Z
L0x03D6:	goto   0x03E3
		goto   0x03DA
L0x03D8:	btfss  0x70,0x1
		goto   0x03E3
L0x03DA:	movlw  0x01
		subwf  0x52,f
		btfss  STATUS,C
		decf   0x53,f
		movf   0x52,W
		iorwf  0x53,W
		btfss  STATUS,Z
		goto   0x039E
		goto   0x037F
L0x03E3:	btfsc  0x73,0x1
		goto   0x03E7
		bsf    0x72,0x6
		goto   0x027A
L0x03E7:	bsf    0x72,0x5
		btfsc  0x74,0x0
L0x03E9:	goto   0x037F
		goto   0x027A
L0x03EB:	bcf    0x72,0x0
		btfss  0x72,0x6
		btfsc  0x72,0x5
		goto   0x0403
L0x03EF:	movlw  0x04
		movwf  0x4E
		clrf   0x4F
L0x03F2:	movlw  0x04
		call   0x034D
		call   0x0106
		incf   0x28,f
		btfsc  STATUS,Z
		incf   0x29,f
L0x03F8:	movf   0x28,W
		movwf  0x20
		movf   0x29,W
		movwf  0x21
		movlw  0x06
		movwf  0x4E
		movlw  0x02
		call   0x034D
		call   0x012A
L0x0401:	call   0x008D
		goto   0x01B4
L0x0403:	clrwdt
		movlw  0x02
		btfsc  0x72,0x6
		movlw  0x06
		call   0x00BD
		btfss  0x77,0x1
		goto   0x0403
		movlw  0xC0
L0x040B:	call   0x00BD
		btfsc  0x72,0x6
		goto   0x01B4
L0x040E:	movlw  0x08
		movwf  0x4E
		clrf   0x4F
		movlw  0x02
		call   0x034D
		call   0x0106
L0x0414:	incf   0x26,f
L0x0415:	btfsc  STATUS,Z
		incf   0x27,f
L0x0417:	movf   0x26,W
L0x0418:	movwf  0x20
		movf   0x27,W
L0x041A:	movwf  0x21
		movlw  0x08
		movwf  0x4E
		movlw  0x02
		call   0x034D
		call   0x012A
		goto   0x01B4
L0x0421:	movf   0x27,W
		movwf  0x73
		goto   0x0187
L0x0424:	movf   0x32,W
		movwf  0x35
		btfsc  0x72,0x3
0427  2C41          goto   0x0441
0428  1CF2          btfss  0x72,0x1
0429  2C34          goto   0x0434
042A  0801          movf   TMR0,W
042B  3AAC          xorlw  0xAC
042C  00D6          movwf  0x56
042D  0901          comf   TMR0,W
042E  3A72          xorlw  0x72
042F  00D7          movwf  0x57
0430  10F2          bcf    0x72,0x1
0431  3030          movlw  0x30
0432  00CE          movwf  0x4E
0433  01CF          clrf   0x4F
0434  3002          movlw  0x02
0435  00D2          movwf  0x52
0436  3004          movlw  0x04
0437  234D          call   0x034D
0438  212A          call   0x012A
0439  3004          movlw  0x04
043A  2106          call   0x0106
043B  0826          movf   0x26,W
043C  00A0          movwf  0x20
043D  0827          movf   0x27,W
043E  00A1          movwf  0x21
043F  0828          movf   0x28,W
0440  00A2          movwf  0x22
0441  0835          movf   0x35,W
0442  2833          goto   0x0033
0443  19F2          btfsc  0x72,0x3
0444  2A7A          goto   0x027A
0445  1BF2          btfsc  0x72,0x7
0446  2A7A          goto   0x027A
0447  3055          movlw  0x55
0448  00A0          movwf  0x20
0449  30AA          movlw  0xAA
044A  00A1          movwf  0x21
044B  3000          movlw  0x0
044C  00CE          movwf  0x4E
044D  01CF          clrf   0x4F
044E  3002          movlw  0x02
044F  234D          call   0x034D
0450  212A          call   0x012A
0451  0856          movf   0x56,W
0452  3AAC          xorlw  0xAC
0453  00A0          movwf  0x20
0454  0857          movf   0x57,W
0455  3A72          xorlw  0x72
0456  00A1          movwf  0x21
0457  3026          movlw  0x26
0458  00CE          movwf  0x4E
0459  01CF          clrf   0x4F
045A  3002          movlw  0x02
045B  234D          call   0x034D
045C  212A          call   0x012A
045D  1672          bsf    0x72,0x4
045E  2A7A          goto   0x027A
045F  19F2          btfsc  0x72,0x3
0460  2C92          goto   0x0492
0461  0C28          rrf    0x28,W
0462  0C27          rrf    0x27,W
0463  00A1          movwf  0x021
0464  0C26          rrf    0x26,W
0465  00A0          movwf  0x20
0466  08D2          movf   0x52
0467  1D03          btfss  STATUS,Z
0468  2C77          goto   0x0477
0469  0856          movf   0x56,W
046A  06A0          xorwf  0x20
046B  0857          movf   0x57,W
046C  06A1          xorwf  0x21
046D  0850          movf   0x50,W
046E  0551          andwf  0x51,W
046F  3AFF          xorlw  0xFF
0470  3004          movlw  0x04
0471  1903          btfsc  STATUS,Z
0472  2C7B          goto   0x047B
0473  235E          call   0x035E
0474  3002          movlw  0x02
0475  235A          call   0x035A
0476  2C7C          goto   0x047C
0477  1CF2          btfss  0x72,0x1
0478  2C8B          goto   0x048B
0479  03D2          decf   0x52,f
047A  3002          movlw  0x02
047B  234D          call   0x034D
047C  3002          movlw  0x02
047D  212A          call   0x012A
047E  3002          movlw  0x02
047F  2106          call   0x0106
0480  0826          movf   0x26,W
0481  06A0          xorwf  0x20,f
0482  00A0          movwf  0x20
0483  1D03          btfss  STATUS,Z
0484  2987          goto   0x0187
0485  0827          movf   0x27,W
0486  06A1          xorwf  0x21,f
0487  00A1          movwf  0x21
0488  1903          btfsc  STATUS,Z
0489  14F0          bsf    0x70,0x1
048A  2987          goto   0x0187
048B  0BD2          decfsz 0x52,f
048C  2C7A          goto   0x047A
048D  0820          movf   0x20,W
048E  00D0          movwf  0x50
048F  0821          movf   0x21,W
0490  00D1          movwf  0x51
0491  2C7A          goto   0x047A
0492  3002          movlw  0x02
0493  234D          call   0x034D
0494  2106          call   0x0106
0495  0826          movf   0x26,W
0496  00A0          movwf  0x20
0497  0827          movf   0x27,W
0498  00A1          movwf  0x21
0499  2987          goto   0x0187
049A  082A          movf   0x2A,W
049B  1703          bsf    STATUS,RP1
049C  008D          movwf  0xD
049D  1303          bcf    STATUS,RP1
049E  082B          movf   0x2B,W
049F  1703          bsf    STATUS,RP1
04A0  008F          movwf  0xF
04A1  1303          bcf    STATUS,RP1
04A2  3400          retlw 0x00
04A3  249A          call   0x049A
04A4  1703          bsf    STATUS,RP1
04A5  1683          bsf    STATUS,RP0
04A6  178C          bsf    PIR1,PSPIF
04A7  140C          bsf    PIR1,TMR1IF
04A8  0000          nop
04A9  0000          nop
04AA  138C          bcf    PIR1,PSPIF
04AB  1283          bcf    STATUS,RP0
04AC  080C          movf   PIR1,W
04AD  1303          bcf    STATUS,RP1
04AE  00A0          movwf  0x20
04AF  0623          xorwf  0x23,W
04B0  00B2          movwf  0x32
04B1  1703          bsf    STATUS,RP1
04B2  080E          movf   0xE,W
04B3  1303          bcf    STATUS,RP1
04B4  00A1          movwf  0x21
04B5  0624          xorwf  0x24,W
04B6  393F          andlw  0x3F
04B7  04B2          iorwf  0x32,f
04B8  3400          retlw 0x00
L0x04B9:  30FF          movlw  0xFF
04BA  00C1          movwf  0x41
04BB  303F          movlw  0x3F
04BC  00C2          movwf  0x42
04BD  3400          retlw 0x00
L0x04BE:  24A3          call   0x04A3
04BF  09A0          comf   0x20,f
04C0  303F          movlw  0x3F
04C1  06A1          xorwf  0x21,f
04C2  3400          retlw 0x00
L0x04C3:  08AC          movf   0x2C,f
04C4  1903          btfsc  STATUS,Z
04C5  2CCE          goto   0x04CE
04C6  082A          movf   0x2A,W
04C7  062B          xorwf  0x2B,W
04C8  3AFF          xorlw  0xFF
04C9  1D03          btfss  STATUS,Z
04CA  3400          retlw 0x00
04CB  01AA          clrf   0x2A
04CC  01AB          clrf   0x2B
04CD  2CD2          goto   0x04D2
04CE  082B          movf   0x2B,W
04CF  39F8          andlw  0xF8
04D0  1903          btfsc  STATUS,Z
04D1  3400          retlw 0x00
04D2  14F0          bsf    0x70,0x1
04D3  3005          movlw  0x05
04D4  00F8          movwf  0x78
04D5  24A3          call   0x04A3
04D6  1903          btfsc  STATUS,Z
04D7  2CDC          goto   0x04DC
04D8  0BF8          decfsz 0x78,f
04D9  2CE2          goto   0x4E2
04DA  10F0          bcf    0x70,0x1
04DB  3400          retlw 0x00
04DC  082A          movf   0x2A,W
04DD  042B          iorwf  0x2B,W
04DE  1D03          btfss  STATUS,Z
04DF  3400          retlw 0x00
04E0  018A          clrf   PCLATH
04E1  2800          goto   L0x0000
04E2  249A          call   0x049A
04E3  0823          movf   0x23,W
04E4  1703          bsf    STATUS,RP1
04E5  008C          movwf  PIR1
04E6  1303          bcf    STATUS,RP1
04E7  0824          movf   0x24,W
04E8  393F          andlw  0x3F
04E9  1703          bsf    STATUS,RP1
04EA  008E          movwf  0xE
04EB  1683          bsf    STATUS,RP0
04EC  178C          bsf    PIR1,PSPIF
04ED  150C          bsf    PIR1,CCP1IF
04EE  3055          movlw  0x55
04EF  008D          movwf  0xD
04F0  30AA          movlw  0xAA
04F1  008D          movwf  0xD
04F2  148C          bsf    PIR1,TMR2IF
04F3  0000          nop
04F4  0000          nop
04F5  0000          nop
04F6  110C          bcf    PIR1,CCP1IF
04F7  138C          bcf    PIR1,PSPIF
04F8  1303          bcf    STATUS,RP1
04F9  1283          bcf    STATUS,RP0
04FA  2CD5          goto   0x04D5
04FB  1703          bsf    STATUS,RP1
04FC  30FE          movlw  0xFE
04FD  008D          movwf  0xD
04FE  301F          movlw  0x1F
04FF  008F          movwf  0xF
0500  1683          bsf    STATUS,RP0
0501  178C          bsf    PIR1,PSPIF
0502  140C          bsf    PIR1,TMR1IF
0503  0000          nop
0504  0000          nop
0505  1283          bcf    STATUS,RP0
0506  10F1          bcf    0x71,0x1
0507  080C          movf   PIR1,W
0508  3A55          xorlw  0x55
0509  1D03          btfss  STATUS,Z
050A  14F1          bsf    0x71,0x1
050B  3A55          xorlw  0x55
050C  1903          btfsc  STATUS,Z
050D  10F1          bcf    0x71,0x1
050E  080E          movf   0xE,W
050F  3A34          xorlw  0x34
0510  1D03          btfss  STATUS,Z
0511  14F1          bsf    0x71,0x1
0512  3A34          xorlw  0x34
0513  1903          btfsc  STATUS,Z
0514  10F1          bcf    0x71,0x1
0515  1683          bsf    STATUS,RP0
0516  138C          bcf    PIR1,PSPIF
0517  1283          bcf    STATUS,RP0
0518  1303          bcf    STATUS,RP1
0519  3400          retlw 0x00
051A  1403          bsf    STATUS,C
051B  0D2A          rlf    0x2A,W
051C  0087          movwf  PORTC
051D  0D2B          rlf    0x2B,W
051E  0088          movwf  PORTD
051F  0D2C          rlf    0x2C,W
0520  0085          movwf  PORTA
0521  3400          retlw 0x00
L0x0522:  1C3C          btfss  0x3C,0x0
0523  2D29          goto   L0x0529
0524  16BC          bsf    0x3C,0x5
0525  1683          bsf    STATUS,RP0
0526  3080          movlw  0x80
0527  0088          movwf  PORTD
0528  1283          bcf    STATUS,RP0
L0x0529:  01B1          clrf   0x31
052A  3009          movlw  PORTE
052B  0084          movwf  FSR
052C  152C          bsf    0x2C,0x2
052D  1CBC          btfss  0x3C,0x1
052E  2D3C          goto   0x053C
052F  1D3C          btfss  0x3C,0x2
0530  2D5E          goto   0x055E
0531  1B2C          btfsc  0x2C,0x6
0532  2D36          goto   0x0536
0533  172C          bsf    0x2C,0x6
0534  18AC          btfsc  0x2C,0x1
0535  17AC          bsf    0x2C,0x7
0536  14AC          bsf    0x2C,0x1
0537  3004          movlw  0x04
0538  00B1          movwf  0x31
0539  3005          movlw  0x05
053A  0084          movwf  FSR
053B  2D5E          goto   0x055E
053C  1C3C          btfss  0x3C,0x0
053D  2D56          goto   0x0556
053E  142C          bsf    0x2C,0x0
053F  1D3C          btfss  0x3C,0x2
0540  2D53          goto   0x0553
0541  1EBC          btfss  0x3C,0x5
0542  2D4E          goto   0x054E
0543  1B2C          btfsc  0x2C,0x6
0544  2D48          goto   0x0548
0545  172C          bsf    0x2C,0x6
0546  1AAB          btfsc  0x2B,0x5
0547  172B          bsf    0x2B,0x6
0548  16AB          bsf    0x2B,0x5
0549  3040          movlw  0x40
054A  00B1          movwf  0x31
054B  3008          movlw  0x08
054C  0084          movwf  FSR
054D  2D53          goto   0x0553
054E  172B          bsf    0x2B,0x6
054F  3080          movlw  0x80
0550  00B1          movwf  0x31
0551  3008          movlw  0x08
0552  0084          movwf  FSR
0553  1DBC          btfss  0x3C,0x3
0554  172B          bsf    0x2B,0x6
0555  2D5E          goto   0x055E
0556  162B          bsf    0x2B,0x4
0557  1D3C          btfss  0x3C,0x2
0558  2D5E          goto   0x055E
0559  152B          bsf    0x2B,0x2
055A  3008          movlw  0x08
055B  00B1          movwf  0x31
055C  3008          movlw  0x08
055D  0084          movwf  FSR
055E  01AD          clrf   0x2D
055F  3001          movlw  0x01
0560  00AE          movwf  0x2E
0561  1976          btfsc  0x76,0x2
0562  2D6D          goto   0x056D
0563  1B3C          btfsc  0x3C,0x6
0564  16AD          bsf    0x2D,0x5
0565  1E3C          btfss  0x3C,0x4
0566  2D6D          goto   0x056D
0567  1DBC          btfss  0x3C,0x3
0568  2D6B          goto   0x056B
0569  17AD          bsf    0x2D,0x7
056A  2D6D          goto   0x056D
056B  183C          btfsc  0x3C,0x0
056C  152D          bsf    0x2D,0x2
056D  20F8          call   0x00F8
056E  3064          movlw  0x64
056F  2176          call   0x0176
0570  300E          movlw  0x0E
0571  0085          movwf  PORTA
0572  30E8          movlw  0xE8
0573  0088          movwf  PORTD
0574  1509          bsf    PORTE,0x2
0575  1409          bsf    PORTE,0x0
0576  3000          movlw  0x00
0577  1976          btfsc  0x76,0x2
0578  30FF          movlw  0xFF
0579  0066          tris   PORTB
057A  1BBC          btfsc  0x3C,0x7
057B  1109          bcf    PORTE,0x2
057C  1CBC          btfss  0x3C,0x1
057D  2D82          goto   0x0582
057E  1A3C          btfsc  0x3C,0x4
057F  2D82          goto   0x0582
0580  1FAC          btfss  0x2C,0x7
0581  2D84          goto   0x0584
0582  17AE          bsf    0x2E,0x7
0583  20F8          call   0x00F8
0584  3014          movlw  0x14
0585  2976          goto   0x0176
0586  308E          movlw  0x8E
0587  06AC          xorwf  0x2C,f
0588  17AE          bsf    0x2E,0x7
0589  20F8          call   0x00F8
058A  3014          movlw  0x14
058B  2976          goto   0x0176
058C  1ABC          btfsc  0x3C,0x5
058D  16AB          bsf    0x2B,0x5
L0x058E:  1D2C          btfss  0x2C,0x2
058F  2586          call   0x0586
0590  19BD          btfsc  0x3D,0x3
0591  2DAA          goto   0x05AA
0592  19BD          btfsc  0x3D,0x3
0593  2DB3          goto   0x05B3
L0x0594:  1403          bsf    STATUS,C
0595  0D2A          rlf    0x2A,W
0596  0087          movwf  PORTC
0597  0D2B          rlf    0x2B,W
0598  0088          movwf  PORTD
0599  0D2C          rlf    0x2C,W
059A  0085          movwf  PORTA
059B  0189          clrf   PORTE
059C  0000          nop
059D  0906          comf   PORTB,W
059E  1FBD          btfss  0x3D,0x7
059F  2DA2          goto   0x05A2
05A0  1409          bsf    PORTE,0x0
05A1  1509          bsf    PORTE,0x2
05A2  1007          bcf    PORTC,0x0
05A3  0189          clrf   PORTE
05A4  00A1          movwf  0x21
05A5  0906          comf   PORTB,W
05A6  00A0          movwf  0x20
05A7  3005          movlw  0x05
05A8  0089          movwf  PORTE
05A9  3400          retlw 0x00
05AA  3000          movlw  0x00
05AB  0066          tris   PORTB
05AC  3090          movlw  0x90
05AD  2638          call   0x0638
05AE  3015          movlw  0x15
05AF  2176          call   0x0176
05B0  30FF          movlw  0xFF
05B1  0066          tris   PORTB
05B2  2D94          goto   L0x0594
05B3  3000          movlw  0x00
05B4  0066          tris   PORTB
05B5  3090          movlw  0x90
05B6  2635          call   0x0635
05B7  2DAE          goto   0x05AE
L0x5B8:  251A          call   0x051A
05B9  1033          bcf    0x33,0x0
05BA  0824          movf   0x24,W
05BB  00B4          movwf  0x34
05BC  083B          movf   0x3B,W
05BD  00F8          movwf  0x78
05BE  0834          movf   0x34,W                        
05BF  0086          movwf  PORTB
05C0  1BBC          btfsc  0x3C,0x7
05C1  2DED          goto   0x05ED
05C2  1109          bcf    PORTE,0x2
05C3  0931          comf   0x31,W
05C4  0580          andwf  INDF,f
05C5  1F3D          btfss  0x3D,0x6
05C6  2330          call   0x0330
05C7  083A          movf   0x3A,W
05C8  1B3D          btfsc  0x3D,0x6
05C9  2176          call   0x0176
05CA  0831          movf   0x31,W
05CB  0480          iorwf  INDF,f
05CC  1509          bsf    PORTE,0x2
05CD  0000          nop
05CE  30FF          movlw  0xFF
05CF  0066          tris   PORTB
05D0  1009          bcf    PORTE,0x0
05D1  2DD2          goto   0x05D2
05D2  1109          bcf    PORTE,0x2
05D3  0000          nop
05D4  0806          movf   PORTB,W
05D5  00A0          movwf  0x20
05D6  1509          bsf    PORTE,0x2
05D7  1409          bsf    PORTE,0x0
05D8  3000          movlw  0x00
05D9  0066          tris   PORTB
05DA  0834          movf   0x34,W
05DB  0620          xorwf  0x20,W
05DC  1903          btfsc  STATUS,Z
05DD  2DE0          goto   0x05E0
05DE  0BF8          decfsz 0x78,f
05DF  2DBE          goto   0x05BE
05E0  1833          btfsc  0x33,0x0
05E1  2DE9          goto   0x05E9
05E2  0820          movf   0x20,W
05E3  00A1          movwf  0x21
05E4  0823          movf   0x23,W
05E5  00B4          movwf  0x34
05E6  1433          bsf    0x33,0x0
05E7  1007          bcf    PORTC,0x0
05E8  2DBC          goto   0x05BC
05E9  233B          call   0x033B
05EA  1903          btfsc  STATUS,Z
05EB  14F0          bsf    0x70,0x1
05EC  3400          retlw 0x00
05ED  1509          bsf    PORTE,0x2
05EE  083A          movf   0x3A,W
05EF  2176          call   0x0176
05F0  1109          bcf    PORTE,0x2
05F1  0000          nop
05F2  30FF          movlw  0xFF
05F3  0066          tris   PORTB
05F4  1009          bcf    PORTE,0x0
05F5  0000          nop
05F6  0806          movf   PORTB,W
05F7  00A0          movwf  0x20
05F8  2DD7          goto   0x05D7
L0x05F9:  1D2C          btfss  0x2C,0x2
05FA  2586          call   0x0586
05FB  1033          bcf    0x33,0x0
05FC  0824          movf   0x24,W
05FD  00B4          movwf  0x34
05FE  1370          bcf    0x70,0x6
05FF  30A0          movlw  0xA0
0600  193D          btfsc  0x3D,0x2
0601  2638          call   0x0638
0602  1403          bsf    STATUS,C
0603  1833          btfsc  0x33,0x0
0604  1003          bcf    STATUS,C
0605  251B          call   0x051B
0606  083B          movf   0x3B,W
0607  00F8          movwf  0x78
0608  0834          movf   0x34,W
0609  0086          movwf  PORTB
060A  1109          bcf    PORTE,0x2
060B  0931          comf   0x31,W
060C  0580          andwf  INDF,f
060D  0831          movf   0x31,W
060E  0480          iorwf  INDF,f
060F  1509          bsf    PORTE,0x2
0610  2330          call   0x0330
0611  2629          call   0x0629
0612  0820          movf   0x20,W
0613  0634          xorwf  0x34,W
0614  1903          btfsc  STATUS,Z
0615  2E1C          goto   0x061C
0616  0BF8          decfsz 0x78,f
0617  2E10          goto   0x0610
0618  1B70          btfsc  0x70,0x6
0619  2E1C          goto   0x061C
061A  1770          bsf    0x70,0x6
061B  2DFF          goto   0x05FF
061C  1833          btfsc  0x33,0x0
061D  2E25          goto   0x0625
061E  0820          movf   0x20,W
061F  00A1          movwf  0x21
0620  0823          movf   0x23,W
0621  00B4          movwf  0x34
0622  1433          bsf    0x33,0x0
0623  1007          bcf    PORTC,0x0
0624  2DFE          goto   0x05FE
0625  233B          call   0x033B
0626  1903          btfsc  STATUS,Z
0627  14F0          bsf    0x70,0x1
0628  3400          retlw 0x00
0629  30FF          movlw  0xFF
062A  0066          tris   PORTB
062B  1109          bcf    PORTE,0x2
062C  1009          bcf    PORTE,0x0
062D  0000          nop
062E  0806          movf   PORTB,W
062F  00A0          movwf  0x20
0630  1409          bsf    PORTE,0x0
0631  1509          bsf    PORTE,0x2
0632  3000          movlw  0x00
0633  0066          tris   PORTB
0634  3400          retlw 0x00
0635  00B2          movwf  0x32
0636  251A          call   0x051A
0637  2E53          goto   0x0653
0638  00B2          movwf  0x32
0639  3055          movlw  0x55
063A  0087          movwf  PORTC
063B  0088          movwf  PORTD
063C  30AA          movlw  0xAA
063D  0086          movwf  PORTB
063E  1109          bcf    PORTE,0x2
063F  0931          comf   0x31,W
0640  0580          andwf  INDF,f
0641  0831          movf   0x31,W
0642  0480          iorwf  INDF,f
0643  1509          bsf    PORTE,0x2
0644  30AA          movlw  0xAA
0645  0087          movwf  PORTC
0646  302A          movlw  0x2A
0647  0088          movwf  PORTD
0648  3055          movlw  0x55
0649  0086          movwf  PORTB
064A  1109          bcf    PORTE,0x2
064B  0931          comf   0x31,W
064C  0580          andwf  INDF,f
064D  0831          movf   0x31,W
064E  0480          iorwf  INDF,f
064F  1509          bsf    PORTE,0x2
0650  3055          movlw  0x55
0651  0087          movwf  PORTC
0652  0088          movwf  PORTD
0653  0832          movf   0x32,W
0654  0086          movwf  PORTB
0655  1109          bcf    PORTE,0x2
0656  0931          comf   0x31,W
0657  0580          andwf  INDF,f
0658  0831          movf   0x31,W
0659  0480          iorwf  INDF,f
065A  1509          bsf    PORTE,0x2
065B  3400          retlw 0x00
065C  1ABC          btfsc  0x3C,0x5
065D  16AB          bsf    0x2B,0x5
065E  1D2C          btfss  0x2C,0x2
065F  2586          call   0x0586
0660  0831          movf   0x31,W
0661  0480          iorwf  INDF,f
0662  1509          bsf    PORTE,0x2
0663  1D3D          btfss  0x3D,0x2
0664  2E6A          goto   0x066A
0665  082A          movf   0x2A,W
0666  0543          andwf  0x43,W
0667  30A0          movlw  0xA0
0668  1903          btfsc  STATUS,Z
0669  2638          call   0x0638
066A  251A          call   0x051A
066B  14F0          bsf    0x70,0x1
066C  0824          movf   0x24,W
066D  0086          movwf  PORTB
066E  1109          bcf    PORTE,0x2
066F  0931          comf   0x31,W
0670  0580          andwf  INDF,f
0671  0831          movf   0x31,W
0672  0480          iorwf  INDF,f
0673  1509          bsf    PORTE,0x2
0674  1007          bcf    PORTC,0x0
0675  0823          movf   0x23,W
0676  0086          movwf  PORTB
0677  1109          bcf    PORTE,0x2
0678  0931          comf   0x31,W
0679  0580          andwf  INDF,f
067A  092A          comf   0x2A,W
067B  0543          andwf  0x43,W
067C  1D03          btfss  STATUS,Z
067D  3400          retlw 0x00
067E  0831          movf   0x31,W
067F  0480          iorwf  INDF,f
0680  1509          bsf    PORTE,0x2
0681  083B          movf   0x3B,W
0682  00F8          movwf  0x78
0683  2330          call   0x0330
0684  30FF          movlw  0xFF
0685  0066          tris   PORTB
0686  1109          bcf    PORTE,0x2
0687  1009          bcf    PORTE,0x0
0688  0823          movf   0x23,W
0689  0606          xorwf  PORTB,W
068A  1903          btfsc  STATUS,Z
068B  2E8F          goto   0x068F
068C  0BF8          decfsz 0x78,f
068D  2E83          goto   0x0683
068E  10F0          bcf    0x70,0x1
068F  1409          bsf    PORTE,0x0
0690  1509          bsf    PORTE,0x2
0691  3000          movlw  0x00
0692  0066          tris   PORTB
0693  3400          retlw 0x00
0694  251A          call   0x051A
0695  1033          bcf    0x33,0x0
0696  0824          movf   0x24,W
0697  00B4          movwf  0x34
0698  083B          movf   0x3B,W
0699  00F8          movwf  0x78
069A  3040          movlw  0x40
069B  193D          btfsc  0x3D,0x2
069C  3010          movlw  0x10
069D  0086          movwf  PORTB
069E  1109          bcf    PORTE,0x2
069F  1105          bcf    PORTA,0x2
06A0  1505          bsf    PORTA,0x2
06A1  1509          bsf    PORTE,0x2
06A2  0834          movf   0x34,W                        
06A3  0086          movwf  PORTB
06A4  1109          bcf    PORTE,0x2
06A5  1105          bcf    PORTA,0x2
06A6  1505          bsf    PORTA,0x2
06A7  1509          bsf    PORTE,0x2
06A8  2330          call   0x0330
06A9  1A3D          btfsc  0x3D,0x4
06AA  2EC5          goto   0x06C5
06AB  30C0          movlw  0xC0
06AC  0086          movwf  PORTB
06AD  1109          bcf    PORTE,0x2
06AE  1105          bcf    PORTA,0x2
06AF  1505          bsf    PORTA,0x2
06B0  1509          bsf    PORTE,0x2
06B1  2629          call   0x0629
06B2  0834          movf   0x34,W
06B3  0620          xorwf  0x20,W
06B4  1903          btfsc  STATUS,Z
06B5  2EB8          goto   0x06B8
06B6  0BF8          decfsz 0x78,f
06B7  2E9A          goto   0x069A                         
06B8  1833          btfsc  0x33,0x0                      
06B9  2EC1          goto   0x06C1                         
06BA  0820          movf   0x20,W                        
06BB  00A1          movwf  0x21                          
06BC  0823          movf   0x23,W                        
06BD  00B4          movwf  0x34                          
06BE  1433          bsf    0x33,0x0                      
06BF  1007          bcf    PORTC,0x0                       
06C0  2E98          goto   0x0698                         
06C1  233B          call   0x033B                         
06C2  1903          btfsc  STATUS,Z                       
06C3  14F0          bsf    0x70,0x1                      
06C4  3400          retlw 0x00
06C5  2629          call   0x0629                         
06C6  1ABD          btfsc  0x3D,0x5                      
06C7  2ECF          goto   0x06CF                         
06C8  0834          movf   0x34,W                        
06C9  0620          xorwf  0x20,W                        
06CA  1903          btfsc  STATUS,Z                       
06CB  2EB8          goto   0x06B8                         
06CC  0BF8          decfsz 0x78,f                          
06CD  2EA8          goto   0x06A8                         
06CE  2EB8          goto   0x06B8                         
06CF  1BA0          btfsc  0x20,0x7                      
06D0  2ED3          goto   0x06D3                         
06D1  0BF8          decfsz 0x78,f                          
06D2  2EA8          goto   0x06A8                         
06D3  30FF          movlw  0xFF                          
06D4  0086          movwf  PORTB
06D5  1109          bcf    PORTE,0x2                       
06D6  1105          bcf    PORTA,0x2                       
06D7  1505          bsf    PORTA,0x2                       
06D8  1509          bsf    PORTE,0x2                       
06D9  2629          call   0x0629                         
06DA  2EB8          goto   0x06B8                         
06DB  183D          btfsc  0x3D,0x0                      
06DC  2EEE          goto   0x06EE                         
06DD  1109          bcf    PORTE,0x2                       
06DE  17AD          bsf    0x2D,0x7                      
06DF  20F8          call   0x00F8                          
06E0  3014          movlw  0x14                          
06E1  2176          call   0x0176                         
06E2  0931          comf   0x31,W                        
06E3  0580          andwf  INDF,f
06E4  083A          movf   0x3A,W                        
06E5  2176          call   0x0176                         
06E6  0831          movf   0x31,W                        
06E7  0480          iorwf  INDF,f
06E8  13AD          bcf    0x2D,0x7                      
06E9  20F8          call   0x00F8                          
06EA  3014          movlw  0x14                          
06EB  2176          call   0x0176                         
06EC  1509          bsf    PORTE,0x2                       
06ED  3400          retlw 0x00
06EE  1DA4          btfss  0x24,0x3                      
06EF  2EF8          goto   0x06F8                         
06F0  3080          movlw  0x80                          
06F1  2638          call   0x0638                         
06F2  3010          movlw  0x10                          
06F3  2638          call   0x0638                         
06F4  251A          call   0x051A                         
06F5  18BD          btfsc  0x3D,0x1                      
06F6  2F50          goto   0x0750                         
06F7  2F01          goto   0x0701                         
06F8  1924          btfsc  0x24,0x2                      
06F9  2F05          goto   0x0705                         
06FA  18A4          btfsc  0x24,0x1                      
06FB  2F03          goto   0x0703                         
06FC  3080          movlw  0x80                          
06FD  2638          call   0x0638                         
06FE  3020          movlw  0x20                          
06FF  2638          call   0x0638                         
0700  251A          call   0x051A                         
0701  083A          movf   0x3A,W                        
0702  2976          goto   0x0176                         
0703  30A0          movlw  0xA0                          
0704  2EFF          goto   0x06FF                         
0705  3080          movlw  0x80                          
0706  2638          call   0x0638                         
0707  3040          movlw  0x40                          
0708  1CA4          btfss  0x24,0x1                      
0709  2EFF          goto   0x06FF                         
070A  2638          call   0x0638                         
070B  251A          call   0x051A                         
070C  1C24          btfss  0x24,0x0                      
070D  1007          bcf    PORTC,0x0                       
070E  0823          movf   0x23,W                        
070F  0086          movwf  PORTB
0710  1109          bcf    PORTE,0x2                       
0711  0931          comf   0x31,W                        
0712  0580          andwf  INDF,f
0713  0831          movf   0x31,W                        
0714  0480          iorwf  INDF,f                           
0715  1509          bsf    PORTE,0x2                       
0716  2F01          goto   0x0701                         
0717  183D          btfsc  0x3D,0x0                      
0718  2F48          goto   0x0748                         
0719  251A          call   0x051A                         
071A  1033          bcf    0x33,0x0                      
071B  01A0          clrf   0x20                          
071C  01A1          clrf   0x21                          
071D  1C23          btfss  0x23,0x0                      
071E  2F2D          goto   0x072D                         
071F  3020          movlw  0x20                          
0720  0086          movwf  PORTB
0721  1109          bcf    PORTE,0x2                       
0722  1105          bcf    PORTA,0x2                       
0723  1505          bsf    PORTA,0x2                       
0724  1509          bsf    PORTE,0x2                       
0725  3020          movlw  0x20                          
0726  0086          movwf  PORTB
0727  1109          bcf    PORTE,0x2                       
0728  1105          bcf    PORTA,0x2                       
0729  1505          bsf    PORTA,0x2                       
072A  1509          bsf    PORTE,0x2                       
072B  083A          movf   0x3A,W                        
072C  2176          call   0x0176                         
072D  30A0          movlw  0xA0                          
072E  0086          movwf  PORTB
072F  1109          bcf    PORTE,0x2                       
0730  1105          bcf    PORTA,0x2                       
0731  1505          bsf    PORTA,0x2                       
0732  1509          bsf    PORTE,0x2                       
0733  2F34          goto   0x0734                         
0734  30FF          movlw  0xFF                          
0735  0066          tris   PORTB
0736  1109          bcf    PORTE,0x2                       
0737  1009          bcf    PORTE,0x0                       
0738  0000          nop                                  
0739  0906          comf   PORTB,W                         
073A  04A0          iorwf  0x20,f                          
073B  1409          bsf    PORTE,0x0                       
073C  1509          bsf    PORTE,0x2                       
073D  3000          movlw  0x00                           
073E  0066          tris   PORTB
073F  1833          btfsc  0x33,0x0                      
0740  2F44          goto   0x0744                         
0741  1433          bsf    0x33,0x0                      
0742  1007          bcf    PORTC,0x0                       
0743  2F2D          goto   0x072D                         
0744  08A0          movf   0x20                          
0745  1903          btfsc  STATUS,Z                       
0746  14F0          bsf    0x70,0x1                      
0747  3400          retlw 0x00
0748  3030          movlw  0x30                          
0749  18BD          btfsc  0x3D,0x1                      
074A  3020          movlw  0x20                          
074B  2635          call   0x0635                         
074C  3030          movlw  0x30                          
074D  18BD          btfsc  0x3D,0x1                      
074E  30D0          movlw  0xD0                          
074F  2635          call   0x0635                         
0750  083A          movf   0x3A,W                        
0751  00F8          movwf  0x78                          
0752  14F0          bsf    0x70,0x1                      
0753  0064          clrwdt                               
0754  30FA          movlw  0xFA                          
0755  2176          call   0x0176                         
0756  2629          call   0x0629                         
0757  1BA0          btfsc  0x20,0x7                      
0758  3400          retlw 0x00
0759  0BF8          decfsz 0x78,f                          
075A  2F53          goto   0x0753                         
075B  10F0          bcf    0x70,0x1                      
075C  3400          retlw 0x00
075D  3020          movlw  0x20                          
075E  0066          tris   PORTB
075F  1688          bsf    PORTD,0x5                       
0760  1487          bsf    PORTC,0x1                       
0761  300F          movlw  0xF                           
0762  00C3          movwf  0x43                          
0763  3032          movlw  0x32                          
0764  2176          call   0x0176                         
0765  1087          bcf    PORTC,0x1                       
0766  30E0          movlw  0xE0                          
0767  27C2          call   0x07C2                         
0768  1487          bsf    PORTC,0x1                       
0769  3400          retlw 0x00
076A  092C          comf   0x2C,W                        
076B  3903          andlw  0x3                           
076C  1D03          btfss  STATUS,Z                       
076D  3400          retlw 0x00
076E  092B          comf   0x2B,W                        
076F  39F8          andlw  0xF8                          
0770  3400          retlw 0x00
0771  082A          movf   0x2A,W                        
0772  0543          andwf  0x43,W                        
0773  1D03          btfss  STATUS,Z                       
0774  2F88          goto   0x0788                         
0775  1487          bsf    PORTC,0x1                       
0776  2F77          goto   0x0777                         
0777  1087          bcf    PORTC,0x1                       
0778  27DB          call   0x07DB                         
0779  276A          call   0x076A                         
077A  3098          movlw  0x98                          
077B  1903          btfsc  STATUS,Z                       
077C  30D0          movlw  0xD0                          
077D  27C2          call   0x07C2                         
077E  3000          movlw  0x0                           
077F  1A86          btfsc  PORTB,0x5                       
0780  2F84          goto   0x0784                         
0781  3E01          addlw  0x1                           
0782  1C03          btfss  STATUS,C                       
0783  2F7F          goto   0x077F                         
0784  30B8          movlw  0xB8                          
0785  27C2          call   0x07C2                         
0786  30FF          movlw  0xFF                          
0787  27C2          call   0x07C2                         
0788  27CF          call   0x07CF                         
0789  00A0          movwf  0x20                          
078A  27CF          call   0x07CF                         
078B  00A1          movwf  0x21                          
078C  2B48          goto   0x0348                         
078D  1087          bcf    PORTC,0x1                       
078E  30A8          movlw  0xA8                          
078F  27C2          call   0x07C2                         
0790  082A          movf   0x2A,W                        
0791  27C2          call   0x07C2                         
0792  3055          movlw  0x55                          
0793  27C2          call   0x07C2                         
0794  083A          movf   0x3A,W                        
0795  00F8          movwf  0x78                          
0796  3001          movlw  0x01                           
0797  2176          call   0x0176                         
0798  1A86          btfsc  PORTB,0x5                       
0799  2F9C          goto   0x079C                         
079A  0BF8          decfsz 0x78,f                          
079B  2F96          goto   0x0796                         
079C  1487          bsf    PORTC,0x1                       
079D  3400          retlw 0x00
079E  14F0          bsf    0x70,0x1                      
079F  082A          movf   0x2A,W                        
07A0  0543          andwf  0x43,W                        
07A1  1D03          btfss  STATUS,Z                       
07A2  2FA9          goto   0x07A9                         
07A3  1087          bcf    PORTC,0x1                       
07A4  27DB          call   0x07DB                         
07A5  30B0          movlw  0xB0                          
07A6  27C2          call   0x07C2                         
07A7  30FF          movlw  0xFF                          
07A8  27C2          call   0x07C2                         
07A9  0823          movf   0x23,W                        
07AA  27C2          call   0x07C2                         
07AB  0824          movf   0x24,W                        
07AC  27C2          call   0x07C2                         
07AD  092A          comf   0x2A,W                        
07AE  0543          andwf  0x43,W                        
07AF  1D03          btfss  STATUS,Z                       
07B0  3400          retlw 0x00
07B1  276A          call   0x076A                         
07B2  30A0          movlw  0xA0                          
07B3  1903          btfsc  STATUS,Z                       
07B4  30F0          movlw  0xF0                          
07B5  27C2          call   0x07C2                         
07B6  3055          movlw  0x55                          
07B7  27C2          call   0x07C2                         
07B8  083B          movf   0x3B,W                        
07B9  00F8          movwf  0x78                          
07BA  2330          call   0x0330                         
07BB  1A86          btfsc  PORTB,0x5                       
07BC  2FC0          goto   0x07C0                         
07BD  0BF8          decfsz 0x78,f                          
07BE  2FBA          goto   0x07BA                         
07BF  10F0          bcf    0x70,0x1                      
07C0  1487          bsf    PORTC,0x1                       
07C1  3400          retlw 0x00
07C2  00B2          movwf  0x32                          
07C3  3008          movlw  0x08                           
07C4  00B3          movwf  0x33                          
07C5  1107          bcf    PORTC,0x2                       
07C6  1BB2          btfsc  0x32,0x7                      
07C7  1507          bsf    PORTC,0x2                       
07C8  0DB2          rlf    0x32,f                          
07C9  1606          bsf    PORTB,0x4                       
07CA  1206          bcf    PORTB,0x4                       
07CB  0BB3          decfsz 0x33,f                          
07CC  2FC5          goto   0x07C5                         
07CD  1107          bcf    PORTC,0x2                       
07CE  3400          retlw 0x00
07CF  3008          movlw  0x08                           
07D0  00B3          movwf  0x33                          
07D1  1003          bcf    STATUS,C                       
07D2  1A86          btfsc  0x6,0x5                       
07D3  1403          bsf    STATUS,C                       
07D4  0DB2          rlf    0x32,f                          
07D5  1606          bsf    PORTB,0x4                       
07D6  1206          bcf    PORTB,0x4                       
07D7  0BB3          decfsz 0x33,f                          
07D8  2FD1          goto   0x07D1                         
07D9  0832          movf   0x32,W                        
07DA  0008          return                               
07DB  3088          movlw  0x88                          
07DC  27C2          call   0x07C2                         
07DD  0C2C          rrf    0x2C,W                        
07DE  00B3          movwf  0x33                          
07DF  0C2B          rrf    0x2B,W                        
07E0  00B2          movwf  0x32                          
07E1  0CB3          rrf    0x33,f                          
07E2  0CB2          rrf    0x32,f                          
07E3  1003          bcf    STATUS,C                       
07E4  0C32          rrf    0x32,W                        
07E5  27C2          call   0x07C2                         
07E6  0E2A          swapf  0x2A,W                        
07E7  390F          andlw  0x0F                           
07E8  00B2          movwf  0x32                          
07E9  0E2B          swapf  0x2B,W                        
07EA  3970          andlw  0x70                          
07EB  0432          iorwf  0x32,W                        
07EC  27C2          call   0x07C2                         
07ED  3000          movlw  0x00                           
07EE  1A86          btfsc  PORTB,0x5                       
07EF  3400          retlw 0x00
07F0  3E01          addlw  0x01                           
07F1  1C03          btfss  STATUS,C                       
07F2  2FEE          goto   0x07EE                         
07F3  3400          retlw 0x00
07F4  3FFF          addlw  0xff                          
07F5  3FFF          addlw  0xff                          
07F6  3FFF          addlw  0xff                          
07F7  3FFF          addlw  0xff                          
07F8  3FFF          addlw  0xff                          
07F9  3FFF          addlw  0xff                          
07FA  3FFF          addlw  0xff                          
07FB  3FFF          addlw  0xff                          
07FC  3FFF          addlw  0xff                          
07FD  3FFF          addlw  0xff                          
07FE  3FFF          addlw  0xff                          
07FF  3FFF          addlw  0xff                          
0800  2F53          goto   0x0753                         
0801  2F72          goto   0x0772                         
0802  2F8A          goto   0x078A                         
0803  2FB0          goto   0x07B0                         
0804  3400          retlw 0x00
0805  2ECB          goto   0x06CB                         
0806  2EEA          goto   0x06EA                         
0807  2F06          goto   0x0706                         
0808  2F2C          goto   0x072C                         
0809  3400          retlw 0x00
080A  28EF          goto   0xEF                          
080B  2922          goto   0x0122                         
080C  2948          goto   0x0148                         
080D  294A          goto   0x014A                         
080E  2924          goto   0x0124                         
080F  28C8          goto   0xC8                          
0810  2922          goto   0x0122                         
0811  2948          goto   0x0148                         
0812  294A          goto   0x014A                         
0813  2924          goto   0x0124                         
0814  28BC          goto   0xBC                          
0815  2922          goto   0x0122                         
0816  2948          goto   0x0148                         
0817  294A          goto   0x014A                         
0818  2924          goto   0x0124                         
0819  28CD          goto   0xCD                          
081A  2922          goto   0x0122                         
081B  2948          goto   0x0148                         
081C  294A          goto   0x014A                         
081D  3400          retlw 0x00
081E  28D9          goto   0xD9                          
081F  2922          goto   0x0122                         
0820  2948          goto   0x0148                         
0821  294A          goto   0x014A                         
0822  2924          goto   0x0124                         
0823  2D32          goto   0x0532                         
0824  2D79          goto   0x0579                         
0825  2DA7          goto   0x05A7                         
0826  2DB7          goto   0x05B7                         
0827  3400          retlw 0x00
0828  28E4          goto   0xE4                          
0829  2922          goto   0x0122                         
082A  2948          goto   0x0148                         
082B  294A          goto   0x014A                         
082C  2924          goto   0x0124                         
082D  2E19          goto   0x0619                         
082E  2E39          goto   0x0639                         
082F  2E4F          goto   0x064F                         
0830  2E61          goto   0x0661                         
0831  3400          retlw 0x00
0832  3004          movlw  0x04                           
0833  1A70          btfsc  0x70,0x4                      
0834  3005          movlw  0x05                           
0835  204E          call   0x004E                          
0836  01A0          clrf   0x20                          
0837  01A1          clrf   0x21                          
0838  083E          movf   0x3E,W                        
0839  0782          addwf  PCL,f
083A  3400          retlw 0x00
083B  3400          retlw 0x00
083C  29B9          goto   0x01B9                         
083D  29B9          goto   0x01B9                         
083E  2A07          goto   0x0207                         
083F  2A07          goto   0x0207                         
0840  296B          goto   0x016B                         
0841  296B          goto   0x016B                         
0842  3400          retlw 0x00
0843  3400          retlw 0x00
0844  3400          retlw 0x00
0845  2A55          goto   0x0255                         
0846  296B          goto   0x016B                         
0847  296B          goto   0x016B                         
0848  3400          retlw 0x00
0849  3400          retlw 0x00
084A  3400          retlw 0x00
084B  3400          retlw 0x00
084C  2AA3          goto   0x02A3                         
084D  2AA3          goto   0x02A3                         
084E  00A6          movwf  0x26                          
084F  083E          movf   0x3E,W                        
0850  0782          addwf  PCL,f
0851  3400          retlw 0x00
0852  3400          retlw 0x00
0853  2B0C          goto   0x030C                         
0854  2B0C          goto   0x030C                         
0855  2B27          goto   0x0327                         
0856  2B27          goto   0x0327                         
0857  2AF1          goto   0x02F1                         
0858  2AF1          goto   0x02F1                         
0859  3400          retlw 0x00
085A  3400          retlw 0x00
085B  3400          retlw 0x00
085C  2B48          goto   0x0348                         
085D  2AF1          goto   0x02F1                         
085E  2AF1          goto   0x02F1                         
085F  3400          retlw 0x00
0860  3400          retlw 0x00
0861  3400          retlw 0x00
0862  3400          retlw 0x00
0863  2B63          goto   0x0363                         
0864  2B63          goto   0x0363                         
0865  083E          movf   0x3E,W                        
0866  0782          addwf  PCL,f
0867  3400          retlw 0x00
0868  3400          retlw 0x00
0869  2BCE          goto   0x03CE                         
086A  2BCE          goto   0x03CE                         
086B  2C18          goto   0x0418                         
086C  2C18          goto   0x0418                         
086D  2B84          goto   0x0384                         
086E  2B84          goto   0x0384                         
086F  3400          retlw 0x00
0870  3400          retlw 0x00
0871  3400          retlw 0x00
0872  2C74          goto   0x0474                         
0873  2B84          goto   0x0384                         
0874  2B84          goto   0x0384                         
0875  3400          retlw 0x00
0876  3400          retlw 0x00
0877  3400          retlw 0x00
0878  3400          retlw 0x00
0879  2CBE          goto   L0x04BE
087A  2CBE          goto   L0x04BE
087B  083E          movf   0x3E,W                        
087C  0782          addwf  0x02                           
087D  2FB1          goto   0x07B1                         
087E  2F2D          goto   0x072D                         
087F  2952          goto   0x0152                         
0880  295B          goto   0x015B                         
0881  2952          goto   0x0152                         
0882  295B          goto   0x015B                         
0883  2952          goto   0x0152                         
0884  295B          goto   0x015B                         
0885  3400          retlw 0x00
0886  3400          retlw 0x00
0887  3400          retlw 0x00
0888  2952          goto   0x0152                         
0889  2952          goto   0x0152                         
088A  295B          goto   0x015B                         
088B  2DBB          goto   0x05BB                         
088C  3400          retlw 0x00
088D  3400          retlw 0x00
088E  3400          retlw 0x00
088F  2952          goto   0x0152                         
0890  295B          goto   0x015B                         
0891  1903          btfsc  STATUS,Z                       
0892  2896          goto   0x0096                          
0893  0BF8          decfsz 0x78,f                          
0894  287B          goto   0x007B                          
0895  3400          retlw 0x00
0896  14F0          bsf    0x70,0x1                      
0897  083C          movf   0x3C,W                        
0898  00F9          movwf  0x79                          
0899  0378          decf   0x78,W                        
089A  023B          subwf  0x3B,W                        
089B  01F8          clrf   0x78                          
089C  08F9          movf   0x79                          
089D  1903          btfsc  STATUS,Z                       
089E  28A2          goto   0x00A2                          
089F  07F8          addwf  0x78,f                          
08A0  03F9          decf   0x79,f                          
08A1  289C          goto   0x009C                          
08A2  083D          movf   0x3D,W                        
08A3  07F8          addwf  0x78		; ???
08A4  1903          btfsc  STATUS,Z                       
08A5  3400          retlw 0x00
08A6  287B          goto   0x007B                          
08A7  0841          movf   0x41,W                        
08A8  06A0          xorwf  0x20,f                          
08A9  0842          movf   0x42,W                        
08AA  06A1          xorwf  0x21,f                          
08AB  3400          retlw 0x00
08AC  018A          clrf   PCLATH                           
08AD  233B          call   0x033B                         
08AE  158A          bsf    PCLATH,0x3                       
08AF  3400          retlw 0x00
08B0  018A          clrf   PCLATH                           
08B1  2330          call   0x0330                         
08B2  158A          bsf    PCLATH,0x3                       
08B3  3400          retlw 0x00
08B4  018A          clrf   PCLATH                           
08B5  2176          call   0x0176                         
08B6  158A          bsf    PCLATH,0x3                       
08B7  3400          retlw 0x00
08B8  018A          clrf   PCLATH                           
08B9  20F8          call   0x00F8                          
08BA  158A          bsf    PCLATH,0x3                       
08BB  3400          retlw 0x00
08BC  3004          movlw  0x04                           
08BD  0067          tris   PORTC
08BE  1688          bsf    PORTD,0x5                       
08BF  1687          bsf    PORTC,0x5                       
08C0  3000          movlw  0x00                           
08C1  00AD          movwf  0x2D                          
08C2  01AE          clrf   0x2E                          
08C3  20B8          call   0x00B8                          
08C4  3014          movlw  0x14                          
08C5  20B4          call   0x00B4                          
08C6  1487          bsf    PORTC,0x1                       
08C7  28F9          goto   0x00F9                          
08C8  3001          movlw  0x01                           
08C9  0067          tris   PORTC
08CA  1509          bsf    PORTE,0x2                       
08CB  3004          movlw  0x04                           
08CC  28F4          goto   0x00F4                          
08CD  1683          bsf    STATUS,RP0                       
08CE  3020          movlw  0x20                          
08CF  0085          movwf  PORTA
08D0  3009          movlw  0x09                           
08D1  0087          movwf  PORTC
08D2  3004          movlw  0x04                           
08D3  0088          movwf  PORTD
08D4  1409          bsf    PORTE,0x0                       
08D5  1283          bcf    STATUS,RP0                       
08D6  1487          bsf    PORTC,0x1                       
08D7  3040          movlw  0x40                          
08D8  28F4          goto   0x00F4                          
08D9  3004          movlw  0x04                           
08DA  0066          tris   PORTB
08DB  0186          clrf   PORTB
08DC  3040          movlw  0x40                          
08DD  00AD          movwf  0x2D                          
08DE  01AE          clrf   0x2E                          
08DF  20B8          call   0x00B8                          
08E0  3014          movlw  0x14                          
08E1  20B4          call   0x00B4                          
08E2  1406          bsf    PORTB,0x0                       
08E3  28F9          goto   0x00F9                          
08E4  3001          movlw  0x1                           
08E5  0067          tris   PORTC
08E6  0187          clrf   PORTC
08E7  01AD          clrf   0x2D                          
08E8  3008          movlw  0x08                           
08E9  00AE          movwf  0x2E                          
08EA  20B8          call   0x00B8                          
08EB  3014          movlw  0x14                          
08EC  20B4          call   0x00B4                          
08ED  1507          bsf    PORTC,0x2                       
08EE  28F9          goto   0x00F9                          
08EF  1683          bsf    STATUS,RP0                       
08F0  1509          bsf    PORTE,0x2                       
08F1  1283          bcf    STATUS,RP0                       
08F2  1786          bsf    PORTB,0x7                       
08F3  3008          movlw  0x08                           
08F4  00AD          movwf  0x2D                          
08F5  01AE          clrf   0x2E                          
08F6  20B8          call   0x00B8                          
08F7  3014          movlw  0x14                          
08F8  20B4          call   0x00B4                          
08F9  17AE          bsf    0x2E,0x7                      
08FA  20B8          call   0x00B8                          
08FB  3014          movlw  0x14                          
08FC  20B4          call   0x00B4                          
08FD  1270          bcf    0x70,0x4                      
08FE  1370          bcf    0x70,0x6                      
08FF  3021          movlw  0x21                          
0900  062B          xorwf  0x2B,W                        
0901  1D03          btfss  STATUS,Z                       
0902  2906          goto   0x0106                         
0903  01B3          clrf   0x33                          
0904  1670          bsf    0x70,0x4                      
0905  2915          goto   0x0115                         
0906  3020          movlw  0x20                          
0907  062B          xorwf  0x2B,W                        
0908  1D03          btfss  STATUS,Z                       
0909  2913          goto   0x0113                         
090A  1C2C          btfss  0x2C,0x0                      
090B  290E          goto   0x010E                         
090C  03AA          decf   0x2A,f                          
090D  1770          bsf    0x70,0x6                      
090E  3000          movlw  0x0                           
090F  204E          call   0x004E                          
0910  2065          call   0x0065                          
0911  01B3          clrf   0x33                          
0912  2915          goto   0x0115                         
0913  082B          movf   0x2B,W                        
0914  00B3          movwf  0x33                          
0915  082A          movf   0x2A,W                        
0916  00B2          movwf  0x32                          
0917  0833          movf   0x33,W                        
0918  0432          iorwf  0x32,W                        
0919  1903          btfsc  STATUS,Z                       
091A  3400          retlw 0x00
091B  3006          movlw  0x06                           
091C  204E          call   0x004E                          
091D  3001          movlw  0x01                           
091E  02B2          subwf  0x32,f                          
091F  1C03          btfss  STATUS,C                       
0920  03B3          decf   0x33,f                          
0921  2917          goto   0x0117                         
0922  3006          movlw  0x06                           
0923  284E          goto   0x004E                          
0924  1B70          btfsc  0x70,0x6                      
0925  2934          goto   0x0134                         
0926  3009          movlw  0x09                           
0927  19BD          btfsc  0x3D,0x3                      
0928  2931          goto   0x0131                         
0929  3002          movlw  0x02                           
092A  204E          call   0x004E                          
092B  2065          call   0x0065                          
092C  3001          movlw  0x01                           
092D  204E          call   0x004E                          
092E  3007          movlw  0x07                           
092F  204E          call   0x004E                          
0930  3008          movlw  0x08                           
0931  204E          call   0x004E                          
0932  083A          movf   0x3A,W                        
0933  28B4          goto   0x00B4                          
0934  1683          bsf    STATUS,RP0                       
0935  1505          bsf    PORTA,0x2                       
0936  1409          bsf    PORTE,0x0                       
0937  1588          bsf    PORTD,0x3                       
0938  301F          movlw  0x1F                          
0939  0086          movwf  PORTB
093A  301C          movlw  0x1C                          
093B  0087          movwf  PORTC
093C  1283          bcf    STATUS,RP0                       
093D  1370          bcf    0x70,0x6                      
093E  3008          movlw  0x08                           
093F  204E          call   0x004E                          
0940  162D          bsf    0x2D,0x4                      
0941  20B8          call   0x00B8                          
0942  083C          movf   0x3C,W                        
0943  20B4          call   0x00B4                          
0944  122D          bcf    0x2D,0x4                      
0945  20B8          call   0x00B8                          
0946  083D          movf   0x3D,W                        
0947  28B4          goto   0x00B4                          
0948  2032          call   0x0032                          
0949  28A7          goto   0x00A7                          
094A  3002          movlw  0x02                           
094B  1A70          btfsc  0x70,0x4                      
094C  3003          movlw  0x03                           
094D  204E          call   0x004E                          
094E  2065          call   0x0065                          
094F  083B          movf   0x3B,W                        
0950  00F8          movwf  0x78                          
0951  287B          goto   0x007B                          
0952  3008          movlw  0x08                           
0953  204E          call   0x004E                          
0954  20B0          call   0x00B0                          
0955  300E          movlw  0x0E                           
0956  204E          call   0x004E                          
0957  18F0          btfsc  0x70,0x1                      
0958  2893          goto   0x0093                          
0959  2032          call   0x0032                          
095A  2891          goto   0x0091                          
095B  1D3D          btfss  0x3D,0x2                      
095C  295F          goto   0x015F                         
095D  1C2A          btfss  0x2A,0x0                      
095E  2969          goto   0x0169                         
095F  3008          movlw  0x08                           
0960  183D          btfsc  0x3D,0x0                      
0961  3018          movlw  0x18                          
0962  204E          call   0x004E                          
0963  20B0          call   0x00B0                          
0964  0BF8          decfsz 0x78,f                          
0965  2963          goto   0x0163                         
0966  300E          movlw  0x0E                           
0967  18BD          btfsc  0x3D,0x1                      
0968  204E          call   0x004E                          
0969  14F0          bsf    0x70,0x1                      
096A  3400          retlw 0x00
096B  1683          bsf    STATUS,RP0                       
096C  1686          bsf    PORTB,0x5                       
096D  1283          bcf    STATUS,RP0                       
096E  1606          bsf    PORTB,0x4                       
096F  1206          bcf    PORTB,0x4                       
0970  1606          bsf    PORTB,0x4                       
0971  1206          bcf    PORTB,0x4                       
0972  1A86          btfsc  PORTB,0x5                       
0973  1420          bsf    0x20,0x0                      
0974  1606          bsf    PORTB,0x4                       
0975  1206          bcf    PORTB,0x4                       
0976  1A86          btfsc  PORTB,0x5                       
0977  14A0          bsf    0x20,0x1                      
0978  1606          bsf    PORTB,0x4                       
0979  1206          bcf    PORTB,0x4                       
097A  1A86          btfsc  PORTB,0x5                       
097B  1520          bsf    0x20,0x2                      
097C  1606          bsf    PORTB,0x4                       
097D  1206          bcf    PORTB,0x4                       
097E  1A86          btfsc  PORTB,0x5                       
097F  15A0          bsf    0x20,0x3                      
0980  1606          bsf    PORTB,0x4                       
0981  1206          bcf    PORTB,0x4                       
0982  1A86          btfsc  PORTB,0x5                       
0983  1620          bsf    0x20,0x4                      
0984  1606          bsf    PORTB,0x4                       
0985  1206          bcf    PORTB,0x4                       
0986  1A86          btfsc  PORTB,0x5                       
0987  16A0          bsf    0x20,0x5                      
0988  1606          bsf    PORTB,0x4                       
0989  1206          bcf    PORTB,0x4                       
098A  1A86          btfsc  PORTB,0x5                       
098B  1720          bsf    0x20,0x6                      
098C  1606          bsf    PORTB,0x4                       
098D  1206          bcf    PORTB,0x4                       
098E  1A86          btfsc  PORTB,0x5                       
098F  17A0          bsf    0x20,0x7                      
0990  1606          bsf    PORTB,0x4                       
0991  1206          bcf    PORTB,0x4                       
0992  1A86          btfsc  PORTB,0x5                       
0993  1421          bsf    0x21,0x0                      
0994  1606          bsf    PORTB,0x4                       
0995  1206          bcf    PORTB,0x4                       
0996  1A86          btfsc  PORTB,0x5                       
0997  14A1          bsf    0x21,0x1                      
0998  1606          bsf    PORTB,0x4                       
0999  1206          bcf    PORTB,0x4                       
099A  1A86          btfsc  PORTB,0x5                       
099B  1521          bsf    0x21,0x2                      
099C  1606          bsf    PORTB,0x4                       
099D  1206          bcf    PORTB,0x4                       
099E  1A86          btfsc  PORTB,0x5                       
099F  15A1          bsf    0x21,0x3                      
09A0  1606          bsf    PORTB,0x4                       
09A1  1206          bcf    PORTB,0x4                       
09A2  1A86          btfsc  PORTB,0x5                       
09A3  1621          bsf    0x21,0x4                      
09A4  1606          bsf    PORTB,0x4                       
09A5  1206          bcf    PORTB,0x4                       
09A6  1A86          btfsc  PORTB,0x5                       
09A7  16A1          bsf    0x21,0x5                      
09A8  1FF0          btfss  0x70,0x7                      
09A9  29B2          goto   0x01B2                         
09AA  1606          bsf    PORTB,0x4                       
09AB  1206          bcf    PORTB,0x4                       
09AC  1A86          btfsc  PORTB,0x5                       
09AD  1721          bsf    0x21,0x6                      
09AE  1606          bsf    PORTB,0x4                       
09AF  1206          bcf    PORTB,0x4                       
09B0  1A86          btfsc  PORTB,0x5                       
09B1  17A1          bsf    0x21,0x7                      
09B2  1606          bsf    PORTB,0x4                       
09B3  1206          bcf    PORTB,0x4                       
09B4  1286          bcf    PORTB,0x5                       
09B5  1683          bsf    STATUS,RP0                       
09B6  1286          bcf    PORTB,0x5                       
09B7  1283          bcf    STATUS,RP0                       
09B8  28AC          goto   0x00AC                          
09B9  1683          bsf    STATUS,RP0                       
09BA  1706          bsf    PORTB,0x6                       
09BB  1283          bcf    STATUS,RP0                       
09BC  1686          bsf    PORTB,0x5                       
09BD  1286          bcf    PORTB,0x5                       
09BE  1686          bsf    PORTB,0x5                       
09BF  1286          bcf    PORTB,0x5                       
09C0  1B06          btfsc  PORTB,0x6                       
09C1  1420          bsf    0x20,0x0                      
09C2  1686          bsf    PORTB,0x5                       
09C3  1286          bcf    PORTB,0x5                       
09C4  1B06          btfsc  PORTB,0x6                       
09C5  14A0          bsf    0x20,0x1                      
09C6  1686          bsf    PORTB,0x5                       
09C7  1286          bcf    PORTB,0x5                       
09C8  1B06          btfsc  PORTB,0x6                       
09C9  1520          bsf    0x20,0x2                      
09CA  1686          bsf    PORTB,0x5                       
09CB  1286          bcf    PORTB,0x5                       
09CC  1B06          btfsc  PORTB,0x6                       
09CD  15A0          bsf    0x20,0x3                      
09CE  1686          bsf    PORTB,0x5                       
09CF  1286          bcf    PORTB,0x5                       
09D0  1B06          btfsc  PORTB,0x6                       
09D1  1620          bsf    0x20,0x4                      
09D2  1686          bsf    PORTB,0x5                       
09D3  1286          bcf    PORTB,0x5                       
09D4  1B06          btfsc  PORTB,0x6                       
09D5  16A0          bsf    0x20,0x5                      
09D6  1686          bsf    PORTB,0x5                       
09D7  1286          bcf    PORTB,0x5                       
09D8  1B06          btfsc  PORTB,0x6                       
09D9  1720          bsf    0x20,0x6                      
09DA  1686          bsf    PORTB,0x5                       
09DB  1286          bcf    PORTB,0x5                       
09DC  1B06          btfsc  PORTB,0x6                       
09DD  17A0          bsf    0x20,0x7                      
09DE  1686          bsf    PORTB,0x5                       
09DF  1286          bcf    PORTB,0x5                       
09E0  1B06          btfsc  PORTB,0x6                       
09E1  1421          bsf    0x21,0x0                      
09E2  1686          bsf    PORTB,0x5                       
09E3  1286          bcf    PORTB,0x5                       
09E4  1B06          btfsc  PORTB,0x6                       
09E5  14A1          bsf    0x21,0x1                      
09E6  1686          bsf    PORTB,0x5                       
09E7  1286          bcf    PORTB,0x5                       
09E8  1B06          btfsc  PORTB,0x6                       
09E9  1521          bsf    0x21,0x2                      
09EA  1686          bsf    PORTB,0x5                       
09EB  1286          bcf    PORTB,0x5                       
09EC  1B06          btfsc  PORTB,0x6                       
09ED  15A1          bsf    0x21,0x3                      
09EE  1686          bsf    PORTB,0x5                       
09EF  1286          bcf    PORTB,0x5                       
09F0  1B06          btfsc  PORTB,0x6                       
09F1  1621          bsf    0x21,0x4                      
09F2  1686          bsf    PORTB,0x5                       
09F3  1286          bcf    PORTB,0x5                       
09F4  1B06          btfsc  PORTB,0x6                       
09F5  16A1          bsf    0x21,0x5                      
09F6  1FF0          btfss  0x70,0x7                      
09F7  2A00          goto   0x0200                         
09F8  1686          bsf    PORTB,0x5                       
09F9  1286          bcf    PORTB,0x5                       
09FA  1B06          btfsc  PORTB,0x6                       
09FB  1721          bsf    0x21,0x6                      
09FC  1686          bsf    PORTB,0x5                       
09FD  1286          bcf    PORTB,0x5                       
09FE  1B06          btfsc  PORTB,0x6                       
09FF  17A1          bsf    0x21,0x7                      
0A00  1686          bsf    PORTB,0x5                       
0A01  1286          bcf    PORTB,0x5                       
0A02  1306          bcf    PORTB,0x6                       
0A03  1683          bsf    STATUS,RP0                       
0A04  1306          bcf    PORTB,0x6                       
0A05  1283          bcf    STATUS,RP0                       
0A06  28AC          goto   0x00AC                          
0A07  1683          bsf    STATUS,RP0                       
0A08  1485          bsf    PORTA,0x1                       
0A09  1283          bcf    STATUS,RP0                       
0A0A  1708          bsf    PORTD,0x6                       
0A0B  1308          bcf    PORTD,0x6                       
0A0C  1708          bsf    PORTD,0x6                       
0A0D  1308          bcf    PORTD,0x6                       
0A0E  1885          btfsc  PORTA,0x1                       
0A0F  1420          bsf    0x20,0x0                      
0A10  1708          bsf    PORTD,0x6                       
0A11  1308          bcf    PORTD,0x6                       
0A12  1885          btfsc  PORTA,0x1                       
0A13  14A0          bsf    0x20,0x1                      
0A14  1708          bsf    PORTD,0x6                       
0A15  1308          bcf    PORTD,0x6                       
0A16  1885          btfsc  PORTA,0x1                       
0A17  1520          bsf    0x20,0x2                      
0A18  1708          bsf    PORTD,0x6                       
0A19  1308          bcf    PORTD,0x6                       
0A1A  1885          btfsc  PORTA,0x1                       
0A1B  15A0          bsf    0x20,0x3                      
0A1C  1708          bsf    PORTD,0x6                       
0A1D  1308          bcf    PORTD,0x6                       
0A1E  1885          btfsc  PORTA,0x1                       
0A1F  1620          bsf    0x20,0x4                      
0A20  1708          bsf    PORTD,0x6                       
0A21  1308          bcf    PORTD,0x6                       
0A22  1885          btfsc  PORTA,0x1                       
0A23  16A0          bsf    0x20,0x5                      
0A24  1708          bsf    PORTD,0x6                       
0A25  1308          bcf    PORTD,0x6                       
0A26  1885          btfsc  PORTA,0x1                       
0A27  1720          bsf    0x20,0x6                      
0A28  1708          bsf    PORTD,0x6                       
0A29  1308          bcf    PORTD,0x6                       
0A2A  1885          btfsc  PORTA,0x1                       
0A2B  17A0          bsf    0x20,0x7                      
0A2C  1708          bsf    PORTD,0x6                       
0A2D  1308          bcf    PORTD,0x6                       
0A2E  1885          btfsc  PORTA,0x1                       
0A2F  1421          bsf    0x21,0x0                      
0A30  1708          bsf    PORTD,0x6                       
0A31  1308          bcf    PORTD,0x6                       
0A32  1885          btfsc  PORTA,0x1                       
0A33  14A1          bsf    0x21,0x1                      
0A34  1708          bsf    PORTD,0x6                       
0A35  1308          bcf    PORTD,0x6                       
0A36  1885          btfsc  PORTA,0x1                       
0A37  1521          bsf    0x21,0x2                      
0A38  1708          bsf    PORTD,0x6                       
0A39  1308          bcf    PORTD,0x6                       
0A3A  1885          btfsc  PORTA,0x1                       
0A3B  15A1          bsf    0x21,0x3                      
0A3C  1708          bsf    PORTD,0x6                       
0A3D  1308          bcf    PORTD,0x6                       
0A3E  1885          btfsc  PORTA,0x1                       
0A3F  1621          bsf    0x21,0x4                      
0A40  1708          bsf    PORTD,0x6                       
0A41  1308          bcf    PORTD,0x6                       
0A42  1885          btfsc  PORTA,0x1                       
0A43  16A1          bsf    0x21,0x5                      
0A44  1FF0          btfss  0x70,0x7                      
0A45  2A4E          goto   0x024E                         
0A46  1708          bsf    PORTD,0x6                       
0A47  1308          bcf    PORTD,0x6                       
0A48  1885          btfsc  PORTA,0x1                       
0A49  1721          bsf    0x21,0x6                      
0A4A  1708          bsf    PORTD,0x6                       
0A4B  1308          bcf    PORTD,0x6                       
0A4C  1885          btfsc  PORTA,0x1                       
0A4D  17A1          bsf    0x21,0x7                      
0A4E  1708          bsf    PORTD,0x6                       
0A4F  1308          bcf    PORTD,0x6                       
0A50  1085          bcf    PORTA,0x1                       
0A51  1683          bsf    STATUS,RP0                       
0A52  1085          bcf    PORTA,0x1                       
0A53  1283          bcf    STATUS,RP0                       
0A54  28AC          goto   0x00AC                          
0A55  1683          bsf    STATUS,RP0                       
0A56  1406          bsf    PORTB,0x0                       
0A57  1283          bcf    STATUS,RP0                       
0A58  1486          bsf    PORTB,0x1                       
0A59  1086          bcf    PORTB,0x1                       
0A5A  1486          bsf    PORTB,0x1                       
0A5B  1086          bcf    PORTB,0x1                       
0A5C  1806          btfsc  PORTB,0x0                       
0A5D  1420          bsf    0x20,0x0                      
0A5E  1486          bsf    PORTB,0x1                       
0A5F  1086          bcf    PORTB,0x1                       
0A60  1806          btfsc  PORTB,0x0                       
0A61  14A0          bsf    0x20,0x1                      
0A62  1486          bsf    PORTB,0x1                       
0A63  1086          bcf    PORTB,0x1                       
0A64  1806          btfsc  PORTB,0x0                       
0A65  1520          bsf    0x20,0x2                      
0A66  1486          bsf    PORTB,0x1                       
0A67  1086          bcf    PORTB,0x1                       
0A68  1806          btfsc  PORTB,0x0                       
0A69  15A0          bsf    0x20,0x3                      
0A6A  1486          bsf    PORTB,0x1                       
0A6B  1086          bcf    PORTB,0x1                       
0A6C  1806          btfsc  PORTB,0x0                       
0A6D  1620          bsf    0x20,0x4                      
0A6E  1486          bsf    PORTB,0x1                       
0A6F  1086          bcf    PORTB,0x1                       
0A70  1806          btfsc  PORTB,0x0                       
0A71  16A0          bsf    0x20,0x5                      
0A72  1486          bsf    PORTB,0x1                       
0A73  1086          bcf    PORTB,0x1                       
0A74  1806          btfsc  PORTB,0x0                       
0A75  1720          bsf    0x20,0x6                      
0A76  1486          bsf    PORTB,0x1                       
0A77  1086          bcf    PORTB,0x1                       
0A78  1806          btfsc  PORTB,0x0                       
0A79  17A0          bsf    0x20,0x7                      
0A7A  1486          bsf    PORTB,0x1                       
0A7B  1086          bcf    PORTB,0x1                       
0A7C  1806          btfsc  PORTB,0x0                       
0A7D  1421          bsf    0x21,0x0                      
0A7E  1486          bsf    PORTB,0x1                       
0A7F  1086          bcf    PORTB,0x1                       
0A80  1806          btfsc  PORTB,0x0                       
0A81  14A1          bsf    0x21,0x1                      
0A82  1486          bsf    PORTB,0x1                       
0A83  1086          bcf    PORTB,0x1                       
0A84  1806          btfsc  PORTB,0x0                       
0A85  1521          bsf    0x21,0x2                      
0A86  1486          bsf    PORTB,0x1                       
0A87  1086          bcf    PORTB,0x1                       
0A88  1806          btfsc  PORTB,0x0                       
0A89  15A1          bsf    0x21,0x3                      
0A8A  1486          bsf    PORTB,0x1                       
0A8B  1086          bcf    PORTB,0x1                       
0A8C  1806          btfsc  PORTB,0x0                       
0A8D  1621          bsf    0x21,0x4                      
0A8E  1486          bsf    PORTB,0x1                       
0A8F  1086          bcf    PORTB,0x1                       
0A90  1806          btfsc  PORTB,0x0                       
0A91  16A1          bsf    0x21,0x5                      
0A92  1FF0          btfss  0x70,0x7                      
0A93  2A9C          goto   0x029C                         
0A94  1486          bsf    PORTB,0x1                       
0A95  1086          bcf    PORTB,0x1                       
0A96  1806          btfsc  PORTB,0x0                       
0A97  1721          bsf    0x21,0x6                      
0A98  1486          bsf    PORTB,0x1                       
0A99  1086          bcf    PORTB,0x1                       
0A9A  1806          btfsc  PORTB,0x0                       
0A9B  17A1          bsf    0x21,0x7                      
0A9C  1486          bsf    PORTB,0x1                       
0A9D  1086          bcf    PORTB,0x1                       
0A9E  1006          bcf    PORTB,0x0                       
0A9F  1683          bsf    STATUS,RP0                       
0AA0  1006          bcf    PORTB,0x0                       
0AA1  1283          bcf    STATUS,RP0                       
0AA2  28AC          goto   0x00AC                          
0AA3  1683          bsf    STATUS,RP0                       
0AA4  1509          bsf    PORTE,0x2                       
0AA5  1283          bcf    STATUS,RP0                       
0AA6  1786          bsf    PORTB,0x7                       
0AA7  1386          bcf    PORTB,0x7                       
0AA8  1786          bsf    PORTB,0x7                       
0AA9  1386          bcf    PORTB,0x7                       
0AAA  1909          btfsc  PORTE,0x2                       
0AAB  1420          bsf    0x20,0x0                      
0AAC  1786          bsf    PORTB,0x7                       
0AAD  1386          bcf    PORTB,0x7                       
0AAE  1909          btfsc  PORTE,0x2                       
0AAF  14A0          bsf    0x20,0x1                      
0AB0  1786          bsf    PORTB,0x7                       
0AB1  1386          bcf    PORTB,0x7                       
0AB2  1909          btfsc  PORTE,0x2                       
0AB3  1520          bsf    0x20,0x2                      
0AB4  1786          bsf    PORTB,0x7                       
0AB5  1386          bcf    PORTB,0x7                       
0AB6  1909          btfsc  PORTE,0x2                       
0AB7  15A0          bsf    0x20,0x3                      
0AB8  1786          bsf    PORTB,0x7                       
0AB9  1386          bcf    PORTB,0x7                       
0ABA  1909          btfsc  PORTE,0x2                       
0ABB  1620          bsf    0x20,0x4                      
0ABC  1786          bsf    PORTB,0x7                       
0ABD  1386          bcf    PORTB,0x7                       
0ABE  1909          btfsc  PORTE,0x2                       
0ABF  16A0          bsf    0x20,0x5                      
0AC0  1786          bsf    PORTB,0x7                       
0AC1  1386          bcf    PORTB,0x7                       
0AC2  1909          btfsc  PORTE,0x2                       
0AC3  1720          bsf    0x20,0x6                      
0AC4  1786          bsf    PORTB,0x7                       
0AC5  1386          bcf    PORTB,0x7                       
0AC6  1909          btfsc  PORTE,0x2                       
0AC7  17A0          bsf    0x20,0x7                      
0AC8  1786          bsf    PORTB,0x7                       
0AC9  1386          bcf    PORTB,0x7                       
0ACA  1909          btfsc  PORTE,0x2                       
0ACB  1421          bsf    0x21,0x0                      
0ACC  1786          bsf    PORTB,0x7                       
0ACD  1386          bcf    PORTB,0x7                       
0ACE  1909          btfsc  PORTE,0x2                       
0ACF  14A1          bsf    0x21,0x1                      
0AD0  1786          bsf    PORTB,0x7                       
0AD1  1386          bcf    PORTB,0x7                       
0AD2  1909          btfsc  PORTE,0x2                       
0AD3  1521          bsf    0x21,0x2                      
0AD4  1786          bsf    PORTB,0x7                       
0AD5  1386          bcf    PORTB,0x7                       
0AD6  1909          btfsc  PORTE,0x2                       
0AD7  15A1          bsf    0x21,0x3                      
0AD8  1786          bsf    PORTB,0x7                       
0AD9  1386          bcf    PORTB,0x7                       
0ADA  1909          btfsc  PORTE,0x2                       
0ADB  1621          bsf    0x21,0x4                      
0ADC  1786          bsf    PORTB,0x7                       
0ADD  1386          bcf    PORTB,0x7                       
0ADE  1909          btfsc  PORTE,0x2                       
0ADF  16A1          bsf    0x21,0x5                      
0AE0  1FF0          btfss  0x70,0x7                      
0AE1  2AEA          goto   0x02EA                         
0AE2  1786          bsf    PORTB,0x7                       
0AE3  1386          bcf    PORTB,0x7                       
0AE4  1909          btfsc  PORTE,0x2                       
0AE5  1721          bsf    0x21,0x6                      
0AE6  1786          bsf    PORTB,0x7                       
0AE7  1386          bcf    PORTB,0x7                       
0AE8  1909          btfsc  PORTE,0x2                       
0AE9  17A1          bsf    0x21,0x7                      
0AEA  1786          bsf    PORTB,0x7                       
0AEB  1386          bcf    PORTB,0x7                       
0AEC  1109          bcf    PORTE,0x2                       
0AED  1683          bsf    STATUS,RP0                       
0AEE  1109          bcf    PORTE,0x2                       
0AEF  1283          bcf    STATUS,RP0                       
0AF0  28AC          goto   0x00AC                          
0AF1  3030          movlw  0x30                          
0AF2  0486          iorwf  PORTB,f
0AF3  1C26          btfss  0x26,0x0                      
0AF4  1286          bcf    PORTB,0x5                       
0AF5  1206          bcf    PORTB,0x4                       
0AF6  0486          iorwf  PORTB,f
0AF7  1CA6          btfss  0x26,0x1                      
0AF8  1286          bcf    PORTB,0x5                       
0AF9  1206          bcf    PORTB,0x4                       
0AFA  0486          iorwf  PORTB,f
0AFB  1D26          btfss  0x26,0x2                      
0AFC  1286          bcf    PORTB,0x5                       
0AFD  1206          bcf    PORTB,0x4                       
0AFE  0486          iorwf  PORTB,f
0AFF  1DA6          btfss  0x26,0x3                      
0B00  1286          bcf    PORTB,0x5                       
0B01  1206          bcf    PORTB,0x4                       
0B02  0486          iorwf  PORTB,f
0B03  1E26          btfss  0x26,0x4                      
0B04  1286          bcf    PORTB,0x5                       
0B05  1206          bcf    PORTB,0x4                       
0B06  0486          iorwf  PORTB,f
0B07  1EA6          btfss  0x26,0x5                      
0B08  1286          bcf    PORTB,0x5                       
0B09  1206          bcf    PORTB,0x4                       
0B0A  1286          bcf    PORTB,0x5                       
0B0B  3400          retlw 0x00
0B0C  3060          movlw  0x60                          
0B0D  0486          iorwf  PORTB,f
0B0E  1C26          btfss  0x26,0x0                      
0B0F  1306          bcf    PORTB,0x6                       
0B10  1286          bcf    PORTB,0x5                       
0B11  0486          iorwf  PORTB,f
0B12  1CA6          btfss  0x26,0x1                      
0B13  1306          bcf    PORTB,0x6                       
0B14  1286          bcf    PORTB,0x5                       
0B15  0486          iorwf  PORTB,f
0B16  1D26          btfss  0x26,0x2                      
0B17  1306          bcf    PORTB,0x6                       
0B18  1286          bcf    PORTB,0x5                       
0B19  0486          iorwf  PORTB,f
0B1A  1DA6          btfss  0x26,0x3                      
0B1B  1306          bcf    PORTB,0x6                       
0B1C  1286          bcf    PORTB,0x5                       
0B1D  0486          iorwf  PORTB,f
0B1E  1E26          btfss  0x26,0x4                      
0B1F  1306          bcf    PORTB,0x6                       
0B20  1286          bcf    PORTB,0x5                       
0B21  0486          iorwf  PORTB,f
0B22  1EA6          btfss  0x26,0x5                      
0B23  1306          bcf    PORTB,0x6                       
0B24  1286          bcf    PORTB,0x5                       
0B25  1306          bcf    PORTB,0x6                       
0B26  3400          retlw 0x00
0B27  3042          movlw  0x42                          
0B28  0485          iorwf  PORTA,f
0B29  0488          iorwf  PORTD,f
0B2A  1C26          btfss  0x26,0x0                      
0B2B  1085          bcf    PORTA,0x1                       
0B2C  1308          bcf    PORTD,0x6                       
0B2D  0485          iorwf  PORTA,f
0B2E  0488          iorwf  PORTD,f
0B2F  1CA6          btfss  0x26,0x1                      
0B30  1085          bcf    PORTA,0x1                       
0B31  1308          bcf    PORTD,0x6                       
0B32  0485          iorwf  PORTA,f
0B33  0488          iorwf  PORTD,f
0B34  1D26          btfss  0x26,0x2                      
0B35  1085          bcf    PORTA,0x1                       
0B36  1308          bcf    PORTD,0x6                       
0B37  0485          iorwf  PORTA,f
0B38  0488          iorwf  PORTD,f
0B39  1DA6          btfss  0x26,0x3                      
0B3A  1085          bcf    PORTA,0x1                       
0B3B  1308          bcf    PORTD,0x6                       
0B3C  0485          iorwf  PORTA,f
0B3D  0488          iorwf  PORTD,f
0B3E  1E26          btfss  0x26,0x4                      
0B3F  1085          bcf    PORTA,0x1                       
0B40  1308          bcf    PORTD,0x6                       
0B41  0485          iorwf  PORTA,f
0B42  0488          iorwf  PORTD,f
0B43  1EA6          btfss  0x26,0x5                      
0B44  1085          bcf    PORTA,0x1                       
0B45  1308          bcf    PORTD,0x6                       
0B46  1085          bcf    PORTA,0x1                       
0B47  3400          retlw 0x00
0B48  3003          movlw  0x03                           
0B49  0486          iorwf  PORTB,f
0B4A  1C26          btfss  0x26,0x0                      
0B4B  1006          bcf    PORTB,0x0                       
0B4C  1086          bcf    PORTB,0x1                       
0B4D  0486          iorwf  PORTB,f
0B4E  1CA6          btfss  0x26,0x1                      
0B4F  1006          bcf    PORTB,0x0                       
0B50  1086          bcf    PORTB,0x1                       
0B51  0486          iorwf  PORTB,f
0B52  1D26          btfss  0x26,0x2                      
0B53  1006          bcf    PORTB,0x0                       
0B54  1086          bcf    PORTB,0x1                       
0B55  0486          iorwf  PORTB,f
0B56  1DA6          btfss  0x26,0x3                      
0B57  1006          bcf    PORTB,0x0                       
0B58  1086          bcf    PORTB,0x1                       
0B59  0486          iorwf  PORTB,f
0B5A  1E26          btfss  0x26,0x4                      
0B5B  1006          bcf    PORTB,0x0                       
0B5C  1086          bcf    PORTB,0x1                       
0B5D  0486          iorwf  PORTB,f
0B5E  1EA6          btfss  0x26,0x5                      
0B5F  1006          bcf    PORTB,0x0                       
0B60  1086          bcf    PORTB,0x1                       
0B61  1006          bcf    PORTB,0x0                       
0B62  3400          retlw 0x00
0B63  3084          movlw  0x84                          
0B64  0489          iorwf  PORTE,f
0B65  0486          iorwf  PORTB,f
0B66  1C26          btfss  0x26,0x0                      
0B67  1109          bcf    PORTE,0x2                       
0B68  1386          bcf    PORTB,0x7                       
0B69  0489          iorwf  PORTE,f
0B6A  0486          iorwf  PORTB,f
0B6B  1CA6          btfss  0x26,0x1                      
0B6C  1109          bcf    PORTE,0x2                       
0B6D  1386          bcf    PORTB,0x7                       
0B6E  0489          iorwf  PORTE,f
0B6F  0486          iorwf  PORTB,f
0B70  1D26          btfss  0x26,0x2                      
0B71  1109          bcf    PORTE,0x2                       
0B72  1386          bcf    PORTB,0x7                       
0B73  0489          iorwf  PORTE,f
0B74  0486          iorwf  PORTB,f
0B75  1DA6          btfss  0x26,0x3                      
0B76  1109          bcf    PORTE,0x2                       
0B77  1386          bcf    PORTB,0x7                       
0B78  0489          iorwf  PORTE,f
0B79  0486          iorwf  PORTB,f
0B7A  1E26          btfss  0x26,0x4                      
0B7B  1109          bcf    PORTE,0x2                       
0B7C  1386          bcf    PORTB,0x7                       
0B7D  0489          iorwf  PORTE,f
0B7E  0486          iorwf  PORTB,f
0B7F  1EA6          btfss  0x26,0x5                      
0B80  1109          bcf    PORTE,0x2                       
0B81  1386          bcf    PORTB,0x7                       
0B82  1109          bcf    PORTE,0x2                       
0B83  3400          retlw 0x00
0B84  3030          movlw  0x30                          
0B85  0486          iorwf  PORTB,f
0B86  1286          bcf    PORTB,0x5                       
0B87  1206          bcf    PORTB,0x4                       
0B88  0486          iorwf  PORTB,f
0B89  1C23          btfss  0x23,0x0                      
0B8A  1286          bcf    PORTB,0x5                       
0B8B  1206          bcf    PORTB,0x4                       
0B8C  0486          iorwf  PORTB,f
0B8D  1CA3          btfss  0x23,0x1                      
0B8E  1286          bcf    PORTB,0x5                       
0B8F  1206          bcf    PORTB,0x4                       
0B90  0486          iorwf  PORTB,f
0B91  1D23          btfss  0x23,0x2                      
0B92  1286          bcf    PORTB,0x5                       
0B93  1206          bcf    PORTB,0x4                       
0B94  0486          iorwf  PORTB,f
0B95  1DA3          btfss  0x23,0x3                      
0B96  1286          bcf    PORTB,0x5                       
0B97  1206          bcf    PORTB,0x4                       
0B98  0486          iorwf  PORTB,f
0B99  1E23          btfss  0x23,0x4                      
0B9A  1286          bcf    PORTB,0x5                       
0B9B  1206          bcf    PORTB,0x4                       
0B9C  0486          iorwf  PORTB,f
0B9D  1EA3          btfss  0x23,0x5                      
0B9E  1286          bcf    PORTB,0x5                       
0B9F  1206          bcf    PORTB,0x4                       
0BA0  0486          iorwf  PORTB,f
0BA1  1F23          btfss  0x23,0x6                      
0BA2  1286          bcf    PORTB,0x5                       
0BA3  1206          bcf    PORTB,0x4                       
0BA4  0486          iorwf  PORTB,f
0BA5  1FA3          btfss  0x23,0x7                      
0BA6  1286          bcf    PORTB,0x5                       
0BA7  1206          bcf    PORTB,0x4                       
0BA8  0486          iorwf  PORTB,f
0BA9  1C24          btfss  0x24,0x0                      
0BAA  1286          bcf    PORTB,0x5                       
0BAB  1206          bcf    PORTB,0x4                       
0BAC  0486          iorwf  PORTB,f
0BAD  1CA4          btfss  0x24,0x1                      
0BAE  1286          bcf    PORTB,0x5                       
0BAF  1206          bcf    PORTB,0x4                       
0BB0  0486          iorwf  PORTB,f
0BB1  1D24          btfss  0x24,0x2                      
0BB2  1286          bcf    PORTB,0x5                       
0BB3  1206          bcf    PORTB,0x4                       
0BB4  0486          iorwf  PORTB,f
0BB5  1DA4          btfss  0x24,0x3                      
0BB6  1286          bcf    PORTB,0x5                       
0BB7  1206          bcf    PORTB,0x4                       
0BB8  0486          iorwf  PORTB,f
0BB9  1E24          btfss  0x24,0x4                      
0BBA  1286          bcf    PORTB,0x5                       
0BBB  1206          bcf    PORTB,0x4                       
0BBC  0486          iorwf  PORTB,f
0BBD  1EA4          btfss  0x24,0x5                      
0BBE  1286          bcf    PORTB,0x5                       
0BBF  1206          bcf    PORTB,0x4                       
0BC0  0486          iorwf  PORTB,f
0BC1  1FF0          btfss  0x70,0x7                      
0BC2  2BCB          goto   0x03CB                         
0BC3  1F24          btfss  0x24,0x6                      
0BC4  1286          bcf    PORTB,0x5                       
0BC5  1206          bcf    PORTB,0x4                       
0BC6  0486          iorwf  PORTB,f
0BC7  1FA4          btfss  0x24,0x7                      
0BC8  1286          bcf    PORTB,0x5                       
0BC9  1206          bcf    PORTB,0x4                       
0BCA  0486          iorwf  PORTB,f
0BCB  1286          bcf    PORTB,0x5                       
0BCC  1206          bcf    PORTB,0x4                       
0BCD  3400          retlw 0x00
0BCE  3060          movlw  0x60                          
0BCF  0486          iorwf  PORTB,f
0BD0  1306          bcf    PORTB,0x6                       
0BD1  1286          bcf    PORTB,0x5                       
0BD2  0486          iorwf  PORTB,f
0BD3  1C23          btfss  0x23,0x0                      
0BD4  1306          bcf    PORTB,0x6                       
0BD5  1286          bcf    PORTB,0x5                       
0BD6  0486          iorwf  PORTB,f
0BD7  1CA3          btfss  0x23,0x1                      
0BD8  1306          bcf    PORTB,0x6                       
0BD9  1286          bcf    PORTB,0x5                       
0BDA  0486          iorwf  PORTB,f
0BDB  1D23          btfss  0x23,0x2                      
0BDC  1306          bcf    PORTB,0x6                       
0BDD  1286          bcf    PORTB,0x5                       
0BDE  0486          iorwf  PORTB,f
0BDF  1DA3          btfss  0x23,0x3                      
0BE0  1306          bcf    PORTB,0x6                       
0BE1  1286          bcf    PORTB,0x5                       
0BE2  0486          iorwf  PORTB,f
0BE3  1E23          btfss  0x23,0x4                      
0BE4  1306          bcf    PORTB,0x6                       
0BE5  1286          bcf    PORTB,0x5                       
0BE6  0486          iorwf  PORTB,f
0BE7  1EA3          btfss  0x23,0x5                      
0BE8  1306          bcf    PORTB,0x6                       
0BE9  1286          bcf    PORTB,0x5                       
0BEA  0486          iorwf  PORTB,f
0BEB  1F23          btfss  0x23,0x6                      
0BEC  1306          bcf    PORTB,0x6                       
0BED  1286          bcf    PORTB,0x5                       
0BEE  0486          iorwf  PORTB,f
0BEF  1FA3          btfss  0x23,0x7                      
0BF0  1306          bcf    PORTB,0x6                       
0BF1  1286          bcf    PORTB,0x5                       
0BF2  0486          iorwf  PORTB,f
0BF3  1C24          btfss  0x24,0x0                      
0BF4  1306          bcf    PORTB,0x6                       
0BF5  1286          bcf    PORTB,0x5                       
0BF6  0486          iorwf  PORTB,f
0BF7  1CA4          btfss  0x24,0x1                      
0BF8  1306          bcf    PORTB,0x6                       
0BF9  1286          bcf    PORTB,0x5                       
0BFA  0486          iorwf  PORTB,f
0BFB  1D24          btfss  0x24,0x2                      
0BFC  1306          bcf    PORTB,0x6                       
0BFD  1286          bcf    PORTB,0x5                       
0BFE  0486          iorwf  PORTB,f
0BFF  1DA4          btfss  0x24,0x3                      
0C00  1306          bcf    PORTB,0x6                       
0C01  1286          bcf    PORTB,0x5                       
0C02  0486          iorwf  PORTB,f
0C03  1E24          btfss  0x24,0x4                      
0C04  1306          bcf    PORTB,0x6                       
0C05  1286          bcf    PORTB,0x5                       
0C06  0486          iorwf  PORTB,f
0C07  1EA4          btfss  0x24,0x5                      
0C08  1306          bcf    PORTB,0x6                       
0C09  1286          bcf    PORTB,0x5                       
0C0A  0486          iorwf  PORTB,f
0C0B  1FF0          btfss  0x70,0x7                      
0C0C  2C15          goto   0x0415                         
0C0D  1F24          btfss  0x24,0x6                      
0C0E  1306          bcf    PORTB,0x6                       
0C0F  1286          bcf    PORTB,0x5                       
0C10  0486          iorwf  PORTB,f
0C11  1FA4          btfss  0x24,0x7                      
0C12  1306          bcf    PORTB,0x6                       
0C13  1286          bcf    PORTB,0x5                       
0C14  0486          iorwf  PORTB,f
0C15  1306          bcf    PORTB,0x6                       
0C16  1286          bcf    PORTB,0x5                       
0C17  3400          retlw 0x00
0C18  3042          movlw  0x42                          
0C19  0485          iorwf  PORTA,f
0C1A  0488          iorwf  0x8                           
0C1B  1085          bcf    PORTA,0x1                       
0C1C  1308          bcf    PORTD,0x6                       
0C1D  0485          iorwf  PORTA,f
0C1E  0488          iorwf  PORTD,f
0C1F  1C23          btfss  0x23,0x0                      
0C20  1085          bcf    PORTA,0x1                       
0C21  1308          bcf    PORTD,0x6                       
0C22  0485          iorwf  PORTA,f
0C23  0488          iorwf  PORTD,f
0C24  1CA3          btfss  0x23,0x1                      
0C25  1085          bcf    PORTA,0x1                       
0C26  1308          bcf    PORTD,0x6                       
0C27  0485          iorwf  PORTA,f
0C28  0488          iorwf  PORTD,f
0C29  1D23          btfss  0x23,0x2                      
0C2A  1085          bcf    PORTA,0x1                       
0C2B  1308          bcf    PORTD,0x6                       
0C2C  0485          iorwf  PORTA,f
0C2D  0488          iorwf  PORTD,f
0C2E  1DA3          btfss  0x23,0x3                      
0C2F  1085          bcf    PORTA,0x1                       
0C30  1308          bcf    PORTD,0x6                       
0C31  0485          iorwf  PORTA,f
0C32  0488          iorwf  PORTD,f
0C33  1E23          btfss  0x23,0x4                      
0C34  1085          bcf    PORTA,0x1                       
0C35  1308          bcf    PORTD,0x6                       
0C36  0485          iorwf  PORTA,f
0C37  0488          iorwf  PORTD,f
0C38  1EA3          btfss  0x23,0x5                      
0C39  1085          bcf    PORTA,0x1                       
0C3A  1308          bcf    PORTD,0x6                       
0C3B  0485          iorwf  PORTA,f
0C3C  0488          iorwf  PORTD,f
0C3D  1F23          btfss  0x23,0x6                      
0C3E  1085          bcf    PORTA,0x1                       
0C3F  1308          bcf    PORTD,0x6                       
0C40  0485          iorwf  PORTA,f
0C41  0488          iorwf  PORTD,f
0C42  1FA3          btfss  0x23,0x7                      
0C43  1085          bcf    PORTA,0x1                       
0C44  1308          bcf    PORTD,0x6                       
0C45  0485          iorwf  PORTA,f
0C46  0488          iorwf  PORTD,f
0C47  1C24          btfss  0x24,0x0                      
0C48  1085          bcf    PORTA,0x1                       
0C49  1308          bcf    PORTD,0x6                       
0C4A  0485          iorwf  PORTA,f
0C4B  0488          iorwf  PORTD,f
0C4C  1CA4          btfss  0x24,0x1                      
0C4D  1085          bcf    PORTA,0x1                       
0C4E  1308          bcf    PORTD,0x6                       
0C4F  0485          iorwf  PORTA,f
0C50  0488          iorwf  PORTD,f
0C51  1D24          btfss  0x24,0x2                      
0C52  1085          bcf    PORTA,0x1                       
0C53  1308          bcf    PORTD,0x6                       
0C54  0485          iorwf  PORTA,f
0C55  0488          iorwf  PORTD,f
0C56  1DA4          btfss  0x24,0x3                      
0C57  1085          bcf    PORTA,0x1                       
0C58  1308          bcf    PORTD,0x6                       
0C59  0485          iorwf  PORTA,f
0C5A  0488          iorwf  PORTD,f
0C5B  1E24          btfss  0x24,0x4                      
0C5C  1085          bcf    PORTA,0x1                       
0C5D  1308          bcf    PORTD,0x6                       
0C5E  0485          iorwf  PORTA,f
0C5F  0488          iorwf  PORTD,f
0C60  1EA4          btfss  0x24,0x5                      
0C61  1085          bcf    PORTA,0x1                       
0C62  1308          bcf    PORTD,0x6                       
0C63  0485          iorwf  PORTA,f
0C64  0488          iorwf  PORTD,f
0C65  1FF0          btfss  0x70,0x7                      
0C66  2C71          goto   0x0471                         
0C67  1F24          btfss  0x24,0x6                      
0C68  1085          bcf    PORTA,0x1                       
0C69  1308          bcf    PORTD,0x6                       
0C6A  0485          iorwf  PORTA,f
0C6B  0488          iorwf  PORTD,f
0C6C  1FA4          btfss  0x24,0x7                      
0C6D  1085          bcf    PORTA,0x1                       
0C6E  1308          bcf    PORTD,0x6                       
0C6F  0485          iorwf  PORTA,f
0C70  0488          iorwf  PORTD,f
0C71  1085          bcf    PORTA,0x1                       
0C72  1308          bcf    PORTD,0x6                       
0C73  3400          retlw 0x00
0C74  3003          movlw  0x03                           
0C75  0486          iorwf  PORTB,f
0C76  1006          bcf    PORTB,0x0                       
0C77  1086          bcf    PORTB,0x1                       
0C78  0486          iorwf  PORTB,f
0C79  1C23          btfss  0x23,0x0                      
0C7A  1006          bcf    PORTB,0x0                       
0C7B  1086          bcf    PORTB,0x1                       
0C7C  0486          iorwf  PORTB,f
0C7D  1CA3          btfss  0x23,0x1                      
0C7E  1006          bcf    PORTB,0x0                       
0C7F  1086          bcf    PORTB,0x1                       
0C80  0486          iorwf  PORTB,f
0C81  1D23          btfss  0x23,0x2                      
0C82  1006          bcf    PORTB,0x0                       
0C83  1086          bcf    PORTB,0x1                       
0C84  0486          iorwf  PORTB,f
0C85  1DA3          btfss  0x23,0x3                      
0C86  1006          bcf    PORTB,0x0                       
0C87  1086          bcf    PORTB,0x1                       
0C88  0486          iorwf  PORTB,f
0C89  1E23          btfss  0x23,0x4                      
0C8A  1006          bcf    PORTB,0x0                       
0C8B  1086          bcf    PORTB,0x1                       
0C8C  0486          iorwf  PORTB,f
0C8D  1EA3          btfss  0x23,0x5                      
0C8E  1006          bcf    PORTB,0x0                       
0C8F  1086          bcf    PORTB,0x1                       
0C90  0486          iorwf  PORTB,f
0C91  1F23          btfss  0x23,0x6                      
0C92  1006          bcf    PORTB,0x0                       
0C93  1086          bcf    PORTB,0x1                       
0C94  0486          iorwf  PORTB,f
0C95  1FA3          btfss  0x23,0x7                      
0C96  1006          bcf    PORTB,0x0                       
0C97  1086          bcf    PORTB,0x1                       
0C98  0486          iorwf  PORTB,f
0C99  1C24          btfss  0x24,0x0                      
0C9A  1006          bcf    PORTB,0x0                       
0C9B  1086          bcf    PORTB,0x1                       
0C9C  0486          iorwf  PORTB,f
0C9D  1CA4          btfss  0x24,0x1                      
0C9E  1006          bcf    PORTB,0x0                       
0C9F  1086          bcf    PORTB,0x1                       
0CA0  0486          iorwf  PORTB,f
0CA1  1D24          btfss  0x24,0x2                      
0CA2  1006          bcf    PORTB,0x0                       
0CA3  1086          bcf    PORTB,0x1                       
0CA4  0486          iorwf  PORTB,f
0CA5  1DA4          btfss  0x24,0x3                      
0CA6  1006          bcf    PORTB,0x0                       
0CA7  1086          bcf    PORTB,0x1                       
0CA8  0486          iorwf  PORTB,f
0CA9  1E24          btfss  0x24,0x4                      
0CAA  1006          bcf    PORTB,0x0                       
0CAB  1086          bcf    PORTB,0x1                       
0CAC  0486          iorwf  PORTB,f
0CAD  1EA4          btfss  0x24,0x5                      
0CAE  1006          bcf    PORTB,0x0                       
0CAF  1086          bcf    PORTB,0x1                       
0CB0  0486          iorwf  PORTB,f
0CB1  1FF0          btfss  0x70,0x7                      
0CB2  2CBB          goto   0x04BB                         
0CB3  1F24          btfss  0x24,0x6                      
0CB4  1006          bcf    PORTB,0x0                       
0CB5  1086          bcf    PORTB,0x1                       
0CB6  0486          iorwf  PORTB,f
0CB7  1FA4          btfss  0x24,0x7                      
0CB8  1006          bcf    PORTB,0x0                       
0CB9  1086          bcf    PORTB,0x1                       
0CBA  0486          iorwf  PORTB,f
0CBB  1006          bcf    PORTB,0x0                       
0CBC  1086          bcf    PORTB,0x1                       
0CBD  3400          retlw 0x00
0CBE  3084          movlw  0x84                          
0CBF  0489          iorwf  PORTE,f
0CC0  0486          iorwf  PORTB,f
0CC1  1109          bcf    PORTE,0x2                       
0CC2  1386          bcf    PORTB,0x7                       
0CC3  0489          iorwf  PORTE,f
0CC4  0486          iorwf  PORTB,f
0CC5  1C23          btfss  0x23,0x0                      
0CC6  1109          bcf    PORTE,0x2                       
0CC7  1386          bcf    PORTB,0x7                       
0CC8  0489          iorwf  PORTE,f
0CC9  0486          iorwf  PORTB,f
0CCA  1CA3          btfss  0x23,0x1                      
0CCB  1109          bcf    PORTE,0x2                       
0CCC  1386          bcf    PORTB,0x7                       
0CCD  0489          iorwf  PORTE,f
0CCE  0486          iorwf  PORTB,f
0CCF  1D23          btfss  0x23,0x2                      
0CD0  1109          bcf    PORTE,0x2                       
0CD1  1386          bcf    PORTB,0x7                       
0CD2  0489          iorwf  PORTE,f
0CD3  0486          iorwf  PORTB,f
0CD4  1DA3          btfss  0x23,0x3                      
0CD5  1109          bcf    PORTE,0x2                       
0CD6  1386          bcf    PORTB,0x7                       
0CD7  0489          iorwf  PORTE,f
0CD8  0486          iorwf  PORTB,f
0CD9  1E23          btfss  0x23,0x4                      
0CDA  1109          bcf    PORTE,0x2                       
0CDB  1386          bcf    PORTB,0x7                       
0CDC  0489          iorwf  PORTE,f
0CDD  0486          iorwf  PORTB,f
0CDE  1EA3          btfss  0x23,0x5                      
0CDF  1109          bcf    PORTE,0x2                       
0CE0  1386          bcf    PORTB,0x7                       
0CE1  0489          iorwf  PORTE,f
0CE2  0486          iorwf  PORTB,f
0CE3  1F23          btfss  0x23,0x6                      
0CE4  1109          bcf    PORTE,0x2                       
0CE5  1386          bcf    PORTB,0x7                       
0CE6  0489          iorwf  PORTE,f
0CE7  0486          iorwf  PORTB,f
0CE8  1FA3          btfss  0x23,0x7                      
0CE9  1109          bcf    PORTE,0x2                       
0CEA  1386          bcf    PORTB,0x7                       
0CEB  0489          iorwf  PORTE,f
0CEC  0486          iorwf  PORTB,f
0CED  1C24          btfss  0x24,0x0                      
0CEE  1109          bcf    PORTE,0x2                       
0CEF  1386          bcf    PORTB,0x7                       
0CF0  0489          iorwf  PORTE,f
0CF1  0486          iorwf  PORTB,f
0CF2  1CA4          btfss  0x24,0x1                      
0CF3  1109          bcf    PORTE,0x2                       
0CF4  1386          bcf    PORTB,0x7                       
0CF5  0489          iorwf  PORTE,f
0CF6  0486          iorwf  PORTB,f
0CF7  1D24          btfss  0x24,0x2                      
0CF8  1109          bcf    PORTE,0x2                       
0CF9  1386          bcf    PORTB,0x7                       
0CFA  0489          iorwf  PORTE,f
0CFB  0486          iorwf  PORTB,f
0CFC  1DA4          btfss  0x24,0x3                      
0CFD  1109          bcf    PORTE,0x2                       
0CFE  1386          bcf    PORTB,0x7                       
0CFF  0489          iorwf  PORTE,f
0D00  0486          iorwf  PORTB,f
0D01  1E24          btfss  0x24,0x4                      
0D02  1109          bcf    PORTE,0x2                       
0D03  1386          bcf    PORTB,0x7                       
0D04  0489          iorwf  PORTE,f
0D05  0486          iorwf  PORTB,f
0D06  1EA4          btfss  0x24,0x5                      
0D07  1109          bcf    PORTE,0x2                       
0D08  1386          bcf    PORTB,0x7                       
0D09  0489          iorwf  PORTE,f
0D0A  0486          iorwf  PORTB,f
0D0B  1FF0          btfss  0x70,0x7                      
0D0C  2D17          goto   0x0517                         
0D0D  1F24          btfss  0x24,0x6                      
0D0E  1109          bcf    PORTE,0x2                       
0D0F  1386          bcf    PORTB,0x7                       
0D10  0489          iorwf  PORTE,f
0D11  0486          iorwf  PORTB,f
0D12  1FA4          btfss  0x24,0x7                      
0D13  1109          bcf    PORTE,0x2                       
0D14  1386          bcf    PORTB,0x7                       
0D15  0489          iorwf  PORTE,f
0D16  0486          iorwf  PORTB,f
0D17  1109          bcf    PORTE,0x2                       
0D18  1386          bcf    PORTB,0x7                       
0D19  3400          retlw 0x00
0D1A  1683          bsf    STATUS,RP0                       
0D1B  1409          bsf    PORTE,0x0                       
0D1C  3008          movlw  0x08                           
0D1D  0088          movwf  PORTD
0D1E  3000          movlw  0x00                           
0D1F  0087          movwf  PORTC
0D20  3000          movlw  0x00                           
0D21  0086          movwf  PORTB,f
0D22  3024          movlw  0x24                          
0D23  0085          movwf PORTA
0D24  1283          bcf    STATUS,RP0                       
0D25  3400          retlw 0x00
0D26  1683          bsf    STATUS,RP0                       
0D27  1409          bsf    PORTE,0x0                       
0D28  30BF          movlw  0xBF                          
0D29  0087          movwf  PORTC
0D2A  302D          movlw  0x2D                          
0D2B  0085          movwf PORTA
0D2C  30D8          movlw  0xD8                          
0D2D  0088          movwf  PORTD
0D2E  300F          movlw  0x0F                           
0D2F  0086          movwf  PORTB
0D30  1283          bcf    STATUS,RP0                       
0D31  3400          retlw 0x00
0D32  251A          call   0x051A                         
0D33  3003          movlw  0x03                           
0D34  00AD          movwf  0x2D                          
0D35  01AE          clrf   0x2E                          
0D36  20B8          call   0x00B8                          
0D37  3002          movlw  0x02                           
0D38  0085          movwf  PORTA
0D39  3013          movlw  0x13                          
0D3A  0086          movwf  PORTB
0D3B  3021          movlw  0x21                          
0D3C  0087          movwf  PORTC
0D3D  0188          clrf   PORTD
0D3E  1109          bcf    PORTE,0x2                       
0D3F  3014          movlw  0x14                          
0D40  20B4          call   0x00B4                          
0D41  1508          bsf    PORTD,0x2                       
0D42  17AE          bsf    0x2E,0x7                      
0D43  20B8          call   0x00B8                          
0D44  3014          movlw  0x14                          
0D45  20B4          call   0x00B4                          
0D46  3004          movlw  0x04                           
0D47  1B2A          btfsc  0x2A,0x6                      
0D48  3810          iorlw  0x10                          
0D49  192A          btfsc  0x2A,0x2                      
0D4A  3840          iorlw  0x40                          
0D4B  1AAA          btfsc  0x2A,0x5                      
0D4C  3880          iorlw  0x80                          
0D4D  0088          movwf  PORTD
0D4E  3000          movlw  0x00                           
0D4F  1AAB          btfsc  0x2B,0x5                      
0D50  3801          iorlw  0x01                           
0D51  1A2B          btfsc  0x2B,0x4                      
0D52  3802          iorlw  0x02                           
0D53  19AB          btfsc  0x2B,0x3                      
0D54  3804          iorlw  0x04                           
0D55  192B          btfsc  0x2B,0x2                      
0D56  3808          iorlw  0x08                           
0D57  18AB          btfsc  0x2B,0x1                      
0D58  3810          iorlw  0x10                          
0D59  182B          btfsc  0x2B,0x0                      
0D5A  3820          iorlw  0x20                          
0D5B  1BAA          btfsc  0x2A,0x7                      
0D5C  3880          iorlw  0x80                          
0D5D  0087          movwf  PORTC
0D5E  3010          movlw  0x10                          
0D5F  18AA          btfsc  0x2A,0x1                      
0D60  3804          iorlw  0x04                           
0D61  182A          btfsc  0x2A,0x0                      
0D62  3808          iorlw  0x08                           
0D63  1B2B          btfsc  0x2B,0x6                      
0D64  3801          iorlw  0x01                           
0D65  1BAB          btfsc  0x2B,0x7                      
0D66  3802          iorlw  0x02                           
0D67  0086          movwf  PORTB
0D68  3002          movlw  0x02                           
0D69  1A2A          btfsc  0x2A,0x4                      
0D6A  3801          iorlw  0x01                           
0D6B  19AA          btfsc  0x2A,0x3                      
0D6C  3808          iorlw  0x08                           
0D6D  0085          movwf  PORTA
0D6E  1786          bsf    PORTB,0x7                       
0D6F  2615          call   0x0615                         
0D70  1386          bcf    PORTB,0x7                       
0D71  2526          call   0x0526                         
0D72  257C          call   0x057C                         
0D73  082B          movf   0x2B,W                        
0D74  3AFE          xorlw  0xFE                          
0D75  1370          bcf    0x70,0x6                      
0D76  1903          btfsc  STATUS,Z                       
0D77  1770          bsf    0x70,0x6                      
0D78  3400          retlw 0x00
0D79  1786          bsf    PORTB,0x7                       
0D7A  2615          call   0x0615                         
0D7B  1386          bcf    PORTB,0x7                       
0D7C  2615          call   0x0615                         
0D7D  1786          bsf    PORTB,0x7                       
0D7E  2615          call   0x0615                         
0D7F  1386          bcf    PORTB,0x7                       
0D80  3000          movlw  0x00                           
0D81  1906          btfsc  PORTB,0x2                       
0D82  3802          iorlw  0x02                           
0D83  1986          btfsc  PORTB,0x3                       
0D84  3801          iorlw  0x01                           
0D85  1B08          btfsc  PORTD,0x6                       
0D86  3804          iorlw  0x04                           
0D87  1985          btfsc  PORTA,0x3                       
0D88  3808          iorlw  0x08                           
0D89  1805          btfsc  PORTA,0x0                       
0D8A  3810          iorlw  0x10                          
0D8B  1B88          btfsc  PORTD,0x7                       
0D8C  3820          iorlw  0x20                          
0D8D  1A08          btfsc  PORTD,0x4                       
0D8E  3840          iorlw  0x40                          
0D8F  1B87          btfsc  PORTC,0x7                       
0D90  3880          iorlw  0x80                          
0D91  00A0          movwf  0x20                          
0D92  01A1          clrf   0x21                          
0D93  1A87          btfsc  PORTC,0x5                       
0D94  1421          bsf    0x21,0x0                      
0D95  1A07          btfsc  PORTC,0x4                       
0D96  14A1          bsf    0x21,0x1                      
0D97  1987          btfsc  PORTC,0x3                       
0D98  1521          bsf    0x21,0x2                      
0D99  1907          btfsc  PORTC,0x2                       
0D9A  15A1          bsf    0x21,0x3                      
0D9B  1887          btfsc  PORTC,0x1                       
0D9C  1621          bsf    0x21,0x4                      
0D9D  1807          btfsc  PORTC,0x0                       
0D9E  16A1          bsf    0x21,0x5                      
0D9F  1806          btfsc  PORTB,0x0                       
0DA0  1721          bsf    0x21,0x6                      
0DA1  1886          btfsc  PORTB,0x1                       
0DA2  17A1          bsf    0x21,0x7                      
0DA3  1786          bsf    PORTB,0x7                       
0DA4  2615          call   0x0615                         
0DA5  1386          bcf    PORTB,0x7                       
0DA6  28AC          goto   0x00AC                          
0DA7  1F70          btfss  0x70,0x6                      
0DA8  28A7          goto   0x00A7                          
0DA9  0820          movf   0x20,W                        
0DAA  00B4          movwf  0x34                          
0DAB  3008          movlw  0x08                           
0DAC  00B5          movwf  0x35                          
0DAD  2579          call   0x0579                         
0DAE  0BB5          decfsz 0x35,f                          
0DAF  2DAD          goto   0x05AD                         
0DB0  0820          movf   0x20,W                        
0DB1  00A1          movwf  0x21                          
0DB2  0834          movf   0x34,W                        
0DB3  00A0          movwf  0x20                          
0DB4  20AC          call   0x00AC                          
0DB5  1370          bcf    0x70,0x6                      
0DB6  28A7          goto   0x00A7                          
0DB7  1B70          btfsc  0x70,0x6                      
0DB8  2DF0          goto   0x05F0                         
0DB9  083B          movf   0x3B,W                        
0DBA  00F8          movwf  0x78                          
0DBB  3004          movlw  0x04                           
0DBC  1B23          btfsc  0x23,0x6                      
0DBD  3810          iorlw  0x10                          
0DBE  1923          btfsc  0x23,0x2                      
0DBF  3840          iorlw  0x40                          
0DC0  1AA3          btfsc  0x23,0x5                      
0DC1  3880          iorlw  0x80                          
0DC2  0088          movwf  0x08                           
0DC3  3000          movlw  0x00                           
0DC4  1AA4          btfsc  0x24,0x5                      
0DC5  3801          iorlw  0x01                           
0DC6  1A24          btfsc  0x24,0x4                      
0DC7  3802          iorlw  0x02                           
0DC8  19A4          btfsc  0x24,0x3                      
0DC9  3804          iorlw  0x04                           
0DCA  1924          btfsc  0x24,0x2                      
0DCB  3808          iorlw  0x08                           
0DCC  18A4          btfsc  0x24,0x1                      
0DCD  3810          iorlw  0x10                          
0DCE  1824          btfsc  0x24,0x0                      
0DCF  3820          iorlw  0x20                          
0DD0  1BA3          btfsc  0x23,0x7                      
0DD1  3880          iorlw  0x80                          
0DD2  0087          movwf  PORTC
0DD3  3010          movlw  0x10                          
0DD4  18A3          btfsc  0x23,0x1                      
0DD5  3804          iorlw  0x04                           
0DD6  1823          btfsc  0x23,0x0                      
0DD7  3808          iorlw  0x08                           
0DD8  1B24          btfsc  0x24,0x6                      
0DD9  3801          iorlw  0x01                           
0DDA  1BA4          btfsc  0x24,0x7                      
0DDB  3802          iorlw  0x02                           
0DDC  0086          movwf  PORTB
0DDD  3002          movlw  0x02                           
0DDE  1A23          btfsc  0x23,0x4                      
0DDF  3801          iorlw  0x01                           
0DE0  19A3          btfsc  0x23,0x3                      
0DE1  3808          iorlw  0x08                           
0DE2  0085          movwf  PORTA
0DE3  251A          call   0x051A                         
0DE4  1509          bsf    PORTE,0x2                       
0DE5  20B0          call   0x00B0                          
0DE6  1786          bsf    PORTB,0x7                       
0DE7  1109          bcf    PORTE,0x2                       
0DE8  2526          call   0x0526                         
0DE9  1386          bcf    PORTB,0x7                       
0DEA  257C          call   0x057C                         
0DEB  1CF0          btfss  0x70,0x1                      
0DEC  2891          goto   0x0091                          
0DED  0BF8          decfsz 0x78,f                          
0DEE  2DBB          goto   0x05BB                         
0DEF  3400          retlw 0x00
0DF0  0841          movf   0x41,W                        
0DF1  00B4          movwf  0x34                          
0DF2  0842          movf   0x42,W                        
0DF3  00B5          movwf  0x35                          
0DF4  3001          movlw  0x01                           
0DF5  00C1          movwf  0x41                          
0DF6  01C2          clrf   0x42                          
0DF7  10F0          bcf    0x70,0x1                      
0DF8  0823          movf   0x23,W                        
0DF9  0541          andwf  0x41,W                        
0DFA  1903          btfsc  STATUS,Z                       
0DFB  25B9          call   0x05B9                         
0DFC  1BC1          btfsc  0x41,0x7                      
0DFD  2E02          goto   0x0602                         
0DFE  2579          call   0x0579                         
0DFF  0D41          rlf    0x41,W                        
0E00  0DC1          rlf    0x41,f                          
0E01  2DF7          goto   0x05F7                         
0E02  1F70          btfss  0x70,0x6                      
0E03  2E0A          goto   0x060A                         
0E04  1370          bcf    0x70,0x6                      
0E05  0820          movf   0x20,W                        
0E06  00B6          movwf  0x36                          
0E07  0824          movf   0x24,W                        
0E08  00A3          movwf  0x23                          
0E09  2DFE          goto   0x05FE                         
0E0A  0820          movf   0x20,W                        
0E0B  00A1          movwf  0x21                          
0E0C  0836          movf   0x36,W                        
0E0D  00A0          movwf  0x20                          
0E0E  0834          movf   0x34,W                        
0E0F  00C1          movwf  0x41                          
0E10  0835          movf   0x35,W                        
0E11  00C2          movwf  0x42                          
0E12  20AC          call   0x00AC                          
0E13  14F0          bsf    0x70,0x1                      
0E14  3400          retlw 0x00
0E15  2E16          goto   0x0616                         
0E16  2E17          goto   0x0617                         
0E17  2E18          goto   0x0618                         
0E18  3400          retlw 0x00
0E19  3009          movlw  0x09                           
0E1A  00AD          movwf  0x2D                          
0E1B  01AE          clrf   0x2E                          
0E1C  20B8          call   0x00B8                          
0E1D  3003          movlw  0x03                           
0E1E  20B4          call   0x00B4                          
0E1F  1688          bsf    PORTD,0x5                       
0E20  17AE          bsf    0x2E,0x7                      
0E21  20B8          call   0x00B8                          
0E22  3003          movlw  0x03                           
0E23  20B4          call   0x00B4                          
0E24  102D          bcf    0x2D,0x0                      
0E25  20B8          call   0x00B8                          
0E26  3003          movlw  0x03                           
0E27  20B4          call   0x00B4                          
0E28  302F          movlw  0x2F                          
0E29  0097          movwf  0x17                          
0E2A  26B9          call   0x06B9                         
0E2B  3000          movlw  0x00                           
0E2C  26B8          call   0x06B8                         
0E2D  300A          movlw  0x0A                           
0E2E  26B8          call   0x06B8                         
0E2F  082A          movf   0x2A,W                        
0E30  26AC          call   0x06AC                         
0E31  082B          movf   0x2B,W                        
0E32  26B8          call   0x06B8                         
0E33  082B          movf   0x2B,W                        
0E34  3AFE          xorlw  0xFE                          
0E35  1370          bcf    0x70,0x6                      
0E36  1903          btfsc  STATUS,Z                       
0E37  1770          bsf    0x70,0x6                      
0E38  3400          retlw 0x00
0E39  3006          movlw  0x06                           
0E3A  2EB8          goto   0x06B8                         
0E3B  3004          movlw  0x04                           
0E3C  26AC          call   0x06AC                         
0E3D  3020          movlw  0x20                          
0E3E  0066          tris   PORTB
0E3F  26B9          call   0x06B9                         
0E40  30F0          movlw  0xF0                          
0E41  1003          bcf    STATUS,C                       
0E42  1606          bsf    PORTB,0x4                       
0E43  1A86          btfsc  PORTB,0x5                       
0E44  1403          bsf    STATUS,C                       
0E45  0CA1          rrf    0x21                          
0E46  0CA0          rrf    0x20                          
0E47  1206          bcf    PORTB,0x4                       
0E48  3E01          addlw  0x1                           
0E49  1C03          btfss  STATUS,C                       
0E4A  2E42          goto   0x0642                         
0E4B  3000          movlw  0x0                           
0E4C  0066          tris   PORTB
0E4D  26B9          call   0x06B9                         
0E4E  28AC          goto   0x00AC                          
0E4F  263B          call   0x063B                         
0E50  1F70          btfss  0x70,0x6                      
0E51  28A7          goto   0x00A7                          
0E52  0820          movf   0x20,W                        
0E53  00B4          movwf  0x34                          
0E54  3008          movlw  0x08                           
0E55  00B5          movwf  0x35                          
0E56  2639          call   0x0639                         
0E57  0BB5          decfsz 0x35,f                          
0E58  2E56          goto   0x0656                         
0E59  263B          call   0x063B                         
0E5A  0820          movf   0x20,W                        
0E5B  00A1          movwf  0x21                          
0E5C  0834          movf   0x34,W                        
0E5D  00A0          movwf  0x20                          
0E5E  20AC          call   0x00AC                          
0E5F  1370          bcf    0x70,0x6                      
0E60  28A7          goto   0x00A7                          
0E61  1B70          btfsc  0x70,0x6                      
0E62  2E87          goto   0x0687                         
0E63  083B          movf   0x3B,W                        
0E64  00F8          movwf  0x78                          
0E65  3002          movlw  0x02                           
0E66  26B8          call   0x06B8                         
0E67  0823          movf   0x23,W                        
0E68  26AC          call   0x06AC                         
0E69  0824          movf   0x24,W                        
0E6A  26B8          call   0x06B8                         
0E6B  3008          movlw  0x08                           
0E6C  26B8          call   0x06B8                         
0E6D  20B0          call   0x00B0                          
0E6E  300E          movlw  0x0E                           
0E6F  26B8          call   0x06B8                         
0E70  263B          call   0x063B                         
0E71  0BF8          decfsz 0x78,f                          
0E72  2E74          goto   0x0674                         
0E73  3400          retlw 0x00
0E74  18F0          btfsc  0x70,0x1                      
0E75  2E6B          goto   0x066B                         
0E76  14F0          bsf    0x70,0x1                      
0E77  083C          movf   0x3C,W                        
0E78  00F9          movwf  0x79                          
0E79  0378          decf   0x78,W                        
0E7A  023B          subwf  0x3B,W                        
0E7B  01F8          clrf   0x78                          
0E7C  08F9          movf   0x79,f                          
0E7D  1903          btfsc  STATUS,Z                       
0E7E  2E82          goto   0x0682                         
0E7F  07F8          addwf  0x78,f                          
0E80  03F9          decf   0x79,f                          
0E81  2E7C          goto   0x067C                         
0E82  083D          movf   0x3D,W                        
0E83  07F8          addwf  0x78,f                          
0E84  1903          btfsc  STATUS,Z                       
0E85  3400          retlw 0x00
0E86  2E6B          goto   0x066B                         
0E87  0841          movf   0x41,W                        
0E88  00B4          movwf  0x34                          
0E89  0842          movf   0x42,W                        
0E8A  00B5          movwf  0x35                          
0E8B  3001          movlw  0x01                           
0E8C  00C1          movwf  0x41                          
0E8D  01C2          clrf   0x42                          
0E8E  10F0          bcf    0x70,0x1                      
0E8F  0823          movf   0x23,W                        
0E90  0541          andwf  0x41,W                        
0E91  1903          btfsc  STATUS,Z                       
0E92  2663          call   0x0663                         
0E93  1BC1          btfsc  0x41,0x7                      
0E94  2E99          goto   0x0699                         
0E95  2639          call   0x0639                         
0E96  0D41          rlf    0x41,W                        
0E97  0DC1          rlf    0x41,f                          
0E98  2E8E          goto   0x068E                         
0E99  1F70          btfss  0x70,0x6                      
0E9A  2EA1          goto   0x06A1                         
0E9B  1370          bcf    0x70,0x6                      
0E9C  0820          movf   0x20,W                        
0E9D  00B6          movwf  0x36                          
0E9E  0824          movf   0x24,W                        
0E9F  00A3          movwf  0x23                          
0EA0  2E95          goto   0x0695                         
0EA1  0820          movf   0x20,W                        
0EA2  00A1          movwf  0x21                          
0EA3  0836          movf   0x36,W                        
0EA4  00A0          movwf  0x20                          
0EA5  0834          movf   0x34,W                        
0EA6  00C1          movwf  0x41                          
0EA7  0835          movf   0x35,W                        
0EA8  00C2          movwf  0x42                          
0EA9  20AC          call   0x00AC                          
0EAA  14F0          bsf    0x70,0x1                      
0EAB  3400          retlw 0x00
0EAC  00B2          movwf  0x32                          
0EAD  30F8          movlw  0xF8                          
0EAE  1606          bsf    PORTB,0x4                       
0EAF  1286          bcf    PORTB,0x5                       
0EB0  1832          btfsc  0x32,0x0                      
0EB1  1686          bsf    PORTB,0x5                       
0EB2  0CB2          rrf    0x32,f                          
0EB3  1206          bcf    PORTB,0x4                       
0EB4  3E01          addlw  0x01                           
0EB5  1C03          btfss  STATUS,C                       
0EB6  2EAE          goto   0x06AE                         
0EB7  3400          retlw 0x00
0EB8  26AC          call   0x06AC                         
0EB9  30E3          movlw  0xE3                          
0EBA  3E01          addlw  0x01                           
0EBB  1C03          btfss  STATUS,C                       
0EBC  2EBA          goto   0x06BA                         
0EBD  3400          retlw 0x00
0EBE  3020          movlw  0x20                          
0EBF  0065          tris   PORTA
0EC0  3000          movlw  0x00                           
0EC1  0066          tris   PORTB
0EC2  0067          tris   PORTC
0EC3  3400          retlw 0x00
0EC4  3024          movlw  0x24                          
0EC5  0065          tris   PORTA
0EC6  303F          movlw  0x3F                          
0EC7  0066          tris   PORTB
0EC8  301F          movlw  0x1F                          
0EC9  0067          tris   PORTC
0ECA  3400          retlw 0x00
0ECB  26C4          call   0x06C4                         
0ECC  1683          bsf    STATUS,RP0                       
0ECD  1688          bsf    PORTD,0x5                       
0ECE  1283          bcf    STATUS,RP0                       
0ECF  3020          movlw  0x20                          
0ED0  00AD          movwf  0x2D                          
0ED1  01AE          clrf   0x2E                          
0ED2  20B8          call   0x00B8                          
0ED3  3090          movlw  0x90                          
0ED4  0088          movwf  0x08                           
0ED5  3014          movlw  0x14                          
0ED6  20B4          call   0x00B4                          
0ED7  17AE          bsf    0x2E,0x7                      
0ED8  20B8          call   0x00B8                          
0ED9  3014          movlw  0x14                          
0EDA  20B4          call   0x00B4                          
0EDB  082A          movf   0x2A,W                        
0EDC  00B2          movwf  0x32                          
0EDD  082B          movf   0x2B,W                        
0EDE  00B3          movwf  0x33                          
0EDF  0833          movf   0x33,W                        
0EE0  0432          iorwf  0x32,W                        
0EE1  1903          btfsc  STATUS,Z                       
0EE2  3400          retlw 0x00
0EE3  1708          bsf    PORTD,0x6                       
0EE4  3001          movlw  0x01                           
0EE5  02B2          subwf  0x32,f                          
0EE6  1308          bcf    PORTD,0x6                       
0EE7  1C03          btfss  STATUS,C                       
0EE8  03B3          decf   0x33,f                          
0EE9  2EDF          goto   0x06DF                         
0EEA  1976          btfsc  0x76,0x2                      
0EEB  3400          retlw 0x00
0EEC  1708          bsf    PORTD,0x6                       
0EED  2EEE          goto   0x06EE                         
0EEE  1308          bcf    PORTD,0x6                       
0EEF  3400          retlw 0x00
0EF0  0D06          rlf    PORTB,W                         
0EF1  00A1          movwf  0x21                          
0EF2  390E          andlw  0x0E                           
0EF3  00A0          movwf  0x20                          
0EF4  0EA0          swapf  0x20                          
0EF5  1807          btfsc  PORTC,0x0                       
0EF6  1620          bsf    0x20,0x4                      
0EF7  1887          btfsc  PORTC,0x1                       
0EF8  15A0          bsf    0x20,0x3                      
0EF9  1907          btfsc  PORTC,0x2                       
0EFA  1520          bsf    0x20,0x2                      
0EFB  1987          btfsc  PORTC,0x3                       
0EFC  14A0          bsf    0x20,0x1                      
0EFD  1A07          btfsc  PORTC,0x4                       
0EFE  1420          bsf    0x20,0x0                      
0EFF  0DA1          rlf    0x21,f                          
0F00  0E21          swapf  0x21,W                        
0F01  390E          andlw  0x0E                           
0F02  1905          btfsc  PORTA,0x2                       
0F03  3801          iorlw  0x01                           
0F04  00A1          movwf  0x21                          
0F05  28AC          goto   0x00AC                          
0F06  1708          bsf    PORTD,0x6                       
0F07  26F0          call   0x06F0                         
0F08  1308          bcf    PORTD,0x6                       
0F09  28A7          goto   0x00A7                          
0F0A  0823          movf   0x23,W                        
0F0B  00B2          movwf  0x32                          
0F0C  0824          movf   0x24,W                        
0F0D  00B3          movwf  0x33                          
0F0E  0E32          swapf  0x32,W                        
0F0F  00B4          movwf  0x34                          
0F10  0C34          rrf    0x34,W                        
0F11  3907          andlw  0x07                           
0F12  00B5          movwf  0x35                          
0F13  0D33          rlf    0x33,W                        
0F14  00B4          movwf  0x34                          
0F15  0D34          rlf    0x34,W                        
0F16  3938          andlw  0x38                          
0F17  0435          iorwf  0x35,W                        
0F18  0086          movwf  PORTB
0F19  3000          movlw  0x0                           
0F1A  1833          btfsc  0x33,0x0                      
0F1B  3804          iorlw  0x04                           
0F1C  0085          movwf  PORTA
0F1D  3000          movlw  0x00                           
0F1E  1A32          btfsc  0x32,0x4                      
0F1F  3801          iorlw  0x01                           
0F20  19B2          btfsc  0x32,0x3                      
0F21  3802          iorlw  0x02                           
0F22  1932          btfsc  0x32,0x2                      
0F23  3804          iorlw  0x04                           
0F24  18B2          btfsc  0x32,0x1                      
0F25  3808          iorlw  0x08                           
0F26  1832          btfsc  0x32,0x0                      
0F27  3810          iorlw  0x10                          
0F28  0087          movwf  PORTC
0F29  083B          movf   0x3B,W                        
0F2A  00F8          movwf  0x78                          
0F2B  3400          retlw 0x00
0F2C  270A          call   0x070A                         
0F2D  26BE          call   0x06BE                         
0F2E  1388          bcf    PORTD,0x7                       
0F2F  20B0          call   0x00B0                          
0F30  1788          bsf    PORTD,0x7                       
0F31  26C4          call   0x06C4                         
0F32  1CF0          btfss  0x70,0x1                      
0F33  2F39          goto   0x0739                         
0F34  1388          bcf    PORTD,0x7                       
0F35  1788          bsf    PORTD,0x7                       
0F36  0BF8          decfsz 0x78,f                          
0F37  2F2D          goto   0x072D                         
0F38  3400          retlw 0x00
0F39  1388          bcf    PORTD,0x7                       
0F3A  26F0          call   0x06F0                         
0F3B  1788          bsf    PORTD,0x7                       
0F3C  2891          goto   0x0091                          
0F3D  1683          bsf    STATUS,RP0                       
0F3E  3020          movlw  0x20                          
0F3F  0085          movwf  PORTA
0F40  3000          movlw  0x00                           
0F41  0086          movwf  PORTB
0F42  0087          movwf  PORTC
0F43  0088          movwf  PORTD
0F44  1009          bcf    PORTE,0x0                       
0F45  1283          bcf    STATUS,RP0                       
0F46  3400          retlw 0x00
0F47  1683          bsf    STATUS,RP0                       
0F48  3024          movlw  0x24                          
0F49  0085          movwf  PORTA
0F4A  307F          movlw  0x7F                          
0F4B  0086          movwf  PORTB
0F4C  3018          movlw  0x18                          
0F4D  0087          movwf  PORTC
0F4E  3008          movlw  0x08                           
0F4F  0088          movwf  PORTD
0F50  1409          bsf    PORTE,0x0                       
0F51  1283          bcf    STATUS,RP0                       
0F52  3400          retlw 0x00
0F53  2747          call   0x0747                         
0F54  1683          bsf    STATUS,RP0                       
0F55  1509          bsf    PORTE,0x2                       
0F56  1283          bcf    STATUS,RP0                       
0F57  3008          movlw  0x08                           
0F58  00AD          movwf  0x2D                          
0F59  01AE          clrf   0x2E                          
0F5A  20B8          call   0x00B8                          
0F5B  1786          bsf    PORTB,0x7                       
0F5C  1507          bsf    PORTC,0x2                       
0F5D  3014          movlw  0x14                          
0F5E  20B4          call   0x00B4                          
0F5F  17AE          bsf    0x2E,0x7                      
0F60  20B8          call   0x00B8                          
0F61  3014          movlw  0x14                          
0F62  20B4          call   0x00B4                          
0F63  082A          movf   0x2A,W                        
0F64  00B2          movwf  0x32                          
0F65  082B          movf   0x2B,W                        
0F66  00B3          movwf  0x33                          
0F67  0833          movf   0x33,W                        
0F68  0432          iorwf  0x32,W                        
0F69  1903          btfsc  STATUS,Z                       
0F6A  3400          retlw 0x00
0F6B  1508          bsf    PORTD,0x2                       
0F6C  3001          movlw  0x01                           
0F6D  02B2          subwf  0x32,f                          
0F6E  1108          bcf    PORTD,0x2                       
0F6F  1C03          btfss  STATUS,C                       
0F70  03B3          decf   0x33,f                          
0F71  2F67          goto   0x0767                         
0F72  1976          btfsc  0x76,0x2                      
0F73  3400          retlw 0x00
0F74  1508          bsf    PORTD,0x2                       
0F75  2F76          goto   0x0776                         
0F76  1108          bcf    PORTD,0x2                       
0F77  3400          retlw 0x00
0F78  0E06          swapf  PORTB,W                         
0F79  3970          andlw  0x70                          
0F7A  1809          btfsc  PORTE,0x0                       
0F7B  3801          iorlw  0x01                           
0F7C  1988          btfsc  PORTD,0x3                       
0F7D  3802          iorlw  0x02                           
0F7E  1A07          btfsc  PORTC,0x4                       
0F7F  3804          iorlw  0x04                           
0F80  1987          btfsc  PORTC,0x3                       
0F81  3808          iorlw  0x08                           
0F82  1905          btfsc  PORTA,0x2                       
0F83  3880          iorlw  0x80                          
0F84  00A0          movwf  0x20                          
0F85  0D06          rlf    PORTB,W                         
0F86  39F0          andlw  0xF0                          
0F87  00A1          movwf  0x21                          
0F88  0EA1          swapf  0x21                          
0F89  28AC          goto   0x00AC                          
0F8A  1508          bsf    PORTD,0x2                       
0F8B  2778          call   0x0778                         
0F8C  1108          bcf    PORTD,0x2                       
0F8D  28A7          goto   0x00A7                          
0F8E  0823          movf   0x23,W                        
0F8F  00B2          movwf  0x32                          
0F90  0824          movf   0x24,W                        
0F91  00B3          movwf  0x33                          
0F92  0E32          swapf  0x32,W                        
0F93  3907          andlw  0x07                           
0F94  00B4          movwf  0x34                          
0F95  0E33          swapf  0x33,W                        
0F96  00B5          movwf  0x35                          
0F97  0C35          rrf    0x35,W                        
0F98  3978          andlw  0x78                          
0F99  0434          iorwf  0x34,W                        
0F9A  3880          iorlw  0x80                          
0F9B  0086          movwf  PORTB
0F9C  3000          movlw  0x00                           
0F9D  1BB2          btfsc  0x32,0x7                      
0F9E  3804          iorlw  0x04                           
0F9F  0085          movwf  PORTA
0FA0  3000          movlw  0x00                           
0FA1  18B2          btfsc  0x32,0x1                      
0FA2  3808          iorlw  0x08                           
0FA3  0088          movwf  PORTD
0FA4  1009          bcf    PORTE,0x0                       
0FA5  1832          btfsc  0x32,0x0                      
0FA6  1409          bsf    PORTE,0x0                       
0FA7  3004          movlw  0x04                           
0FA8  1932          btfsc  0x32,0x2                      
0FA9  3810          iorlw  0x10                          
0FAA  19B2          btfsc  0x32,0x3                      
0FAB  3808          iorlw  0x08                           
0FAC  00B1          movwf  0x31                          
0FAD  083B          movf   0x3B,W                        
0FAE  00F8          movwf  0x78                          
0FAF  3400          retlw 0x00
0FB0  278E          call   0x078E                         
0FB1  273D          call   0x073D                         
0FB2  0831          movf   0x31,W                        
0FB3  0087          movwf  PORTC
0FB4  1107          bcf    PORTC,0x2                       
0FB5  20B0          call   0x00B0                          
0FB6  1507          bsf    PORTC,0x2                       
0FB7  2747          call   0x0747                         
0FB8  1CF0          btfss  0x70,0x1                      
0FB9  2FBF          goto   0x07BF                         
0FBA  1107          bcf    PORTC,0x2                       
0FBB  1507          bsf    PORTC,0x2                       
0FBC  0BF8          decfsz 0x78,f                          
0FBD  2FB1          goto   0x07B1                         
0FBE  3400          retlw 0x00
0FBF  1107          bcf    PORTC,0x2                       
0FC0  2778          call   0x0778                         
0FC1  1507          bsf    PORTC,0x2                       
0FC2  2891          goto   0x0091                          
0FC3  3FFF          addlw  0xff                          
0FC4  3FFF          addlw  0xff                          
0FC5  3FFF          addlw  0xff                          
0FC6  3FFF          addlw  0xff                          
0FC7  3FFF          addlw  0xff                          
0FC8  3FFF          addlw  0xff                          
0FC9  3FFF          addlw  0xff                          
0FCA  3FFF          addlw  0xff                          
0FCB  3FFF          addlw  0xff                          
0FCC  3FFF          addlw  0xff                          
0FCD  3FFF          addlw  0xff                          
0FCE  3FFF          addlw  0xff                          
0FCF  3FFF          addlw  0xff                          
0FD0  3FFF          addlw  0xff                          
0FD1  3FFF          addlw  0xff                          
0FD2  3FFF          addlw  0xff                          
0FD3  3FFF          addlw  0xff                          
0FD4  3FFF          addlw  0xff                          
0FD5  3FFF          addlw  0xff                          
0FD6  3FFF          addlw  0xff                          
0FD7  3FFF          addlw  0xff                          
0FD8  3FFF          addlw  0xff                          
0FD9  3FFF          addlw  0xff                          
0FDA  3FFF          addlw  0xff                          
0FDB  3FFF          addlw  0xff                          
0FDC  3FFF          addlw  0xff                          
0FDD  3FFF          addlw  0xff                          
0FDE  3FFF          addlw  0xff                          
0FDF  3FFF          addlw  0xff                          
0FE0  3FFF          addlw  0xff                          
0FE1  3FFF          addlw  0xff                          
0FE2  3FFF          addlw  0xff                          
0FE3  3FFF          addlw  0xff                          
0FE4  3FFF          addlw  0xff                          
0FE5  3FFF          addlw  0xff                          
0FE6  3FFF          addlw  0xff                          
0FE7  3FFF          addlw  0xff                          
0FE8  3FFF          addlw  0xff                          
0FE9  3FFF          addlw  0xff                          
0FEA  3FFF          addlw  0xff                          
0FEB  3FFF          addlw  0xff                          
0FEC  3FFF          addlw  0xff                          
0FED  3FFF          addlw  0xff                          
0FEE  3FFF          addlw  0xff                          
0FEF  3FFF          addlw  0xff                          
0FF0  3FFF          addlw  0xff                          
0FF1  3FFF          addlw  0xff                          
0FF2  3FFF          addlw  0xff                          
0FF3  3FFF          addlw  0xff                          
0FF4  3FFF          addlw  0xff                          
0FF5  3FFF          addlw  0xff                          
0FF6  3FFF          addlw  0xff                          
0FF7  3FFF          addlw  0xff                          
0FF8  3FFF          addlw  0xff                          
0FF9  3FFF          addlw  0xff                          
0FFA  3FFF          addlw  0xff                          
0FFB  3FFF          addlw  0xff                          
0FFC  3FFF          addlw  0xff                          
0FFD  3FFF          addlw  0xff                          
0FFE  3FFF          addlw  0xff                          
0FFF  3FFF          addlw  0xff                          
1000  2832          goto   0x0032                          
1001  3400          retlw 0x00
1002  286E          goto   0x006E                          
1003  2870          goto   0x0070                          
1004  2868          goto   0x0068                          
1005  2AA0          goto   0x02A0                         
1006  3400          retlw 0x00
1007  2B42          goto   0x0342                         
1008  2ACB          goto   0x02CB                         
1009  2B35          goto   0x0335                         
100A  2B7C          goto   0x037C                         
100B  3400          retlw 0x00
100C  2BCB          goto   0x03CB                         
100D  2C14          goto   0x0414                         
100E  2C56          goto   0x0456                         
100F  2C63          goto   0x0463                         
1010  2C9F          goto   0x049F                         
1011  2CE0          goto   0x04E0                         
1012  2CA2          goto   0x04A2                         
1013  2CD6          goto   0x04D6                         
1014  2CF8          goto   0x04F8                         
1015  3400          retlw 0x00
1016  2D5C          goto   0x055C                         
1017  2D18          goto   0x0518                         
1018  2D45          goto   0x0545                         
1019  2D98          goto   0x0598                         
101A  3400          retlw 0x00
101B  2D5C          goto   0x055C                         
101C  2D18          goto   0x0518                         
101D  2D45          goto   0x0545                         
101E  2DAF          goto   0x05AF                         
101F  3400          retlw 0x00
1020  2DC9          goto   0x05C9                         
1021  2E18          goto   0x0618                         
1022  2E4D          goto   0x064D                         
1023  2E5B          goto   0x065B                         
1024  3400          retlw 0x00
1025  2E85          goto   0x0685                         
1026  2EDB          goto   0x06DB                         
1027  2EC5          goto   0x06C5                         
1028  2F0A          goto   0x070A                         
1029  3400          retlw 0x00
102A  2F69          goto   0x0769                         
102B  2F8D          goto   0x078D                         
102C  3400          retlw 0x00
102D  2FBE          goto   0x07BE                         
102E  3400          retlw 0x00
102F  2FE9          goto   0x07E9                         
1030  2FD5          goto   0x07D5                         
1031  3400          retlw 0x00
1032  01AD          clrf   0x2D                          
1033  083C          movf   0x3C,W                        
1034  0782          addwf  PCL,f
1035  28FD          goto   0xFD                          
1036  2957          goto   0x0157                         
1037  29CA          goto   0x01CA                         
1038  2A38          goto   0x0238                         
1039  1003          bcf    STATUS,C                       
103A  083C          movf   0x3C,W                        
103B  0782          addwf  PCL,f
103C  290C          goto   0x010C                         
103D  296D          goto   0x016D                         
103E  29DC          goto   0x01DC                         
103F  2A4A          goto   0x024A                         
1040  00B2          movwf  0x32                          
1041  083C          movf   0x3C,W                        
1042  0782          addwf  PCL,f
1043  2912          goto   0x0112                         
1044  2973          goto   0x0173                         
1045  29E2          goto   0x01E2                         
1046  2A50          goto   0x0250                         
1047  083C          movf   0x3C,W                        
1048  0782          addwf  PCL,f
1049  2936          goto   0x0136                         
104A  299F          goto   0x019F                         
104B  2A0E          goto   0x020E                         
104C  2A7C          goto   0x027C                         
104D  083C          movf   0x3C,W                        
104E  0782          addwf  PCL,f
104F  290F          goto   0x010F                         
1050  2970          goto   0x0170                         
1051  29DF          goto   0x01DF                         
1052  2A4D          goto   0x024D                         
1053  0841          movf   0x41,W                        
1054  06A0          xorwf  0x20                          
1055  0842          movf   0x42,W                        
1056  06A1          xorwf  0x21                          
1057  3400          retlw 0x00
1058  018A          clrf   PCLATH                           
1059  233B          call   0x033B                         
105A  160A          bsf    PCLATH,0x4                       
105B  3400          retlw 0x00
105C  018A          clrf   PCLATH                           
105D  2330          call   0x0330                         
105E  160A          bsf    PCLATH,0x4                       
105F  3400          retlw 0x00
1060  018A          clrf   PCLATH                           
1061  2176          call   0x0176                         
1062  160A          bsf    PCLATH,0x4                       
1063  3400          retlw 0x00
1064  018A          clrf   PCLATH                           
1065  20F8          call   0x00F8                          
1066  160A          bsf    PCLATH,0x4                       
1067  3400          retlw 0x00
1068  303A          movlw  0x3A                          
1069  00B3          movwf  0x33                          
106A  3080          movlw  0x80                          
106B  2040          call   0x0040                          
106C  083A          movf   0x3A,W                        
106D  2860          goto   0x0060                          
106E  20D7          call   0x00D7                          
106F  2853          goto   0x0053                          
1070  14F0          bsf    0x70,0x1                      
1071  3002          movlw  0x02                           
1072  00B3          movwf  0x33                          
1073  3010          movlw  0x10                          
1074  183D          btfsc  0x3D,0x0                      
1075  28A2          goto   0x00A2                          
1076  182C          btfsc  0x2C,0x0                      
1077  3011          movlw  0x11                          
1078  1CAC          btfss  0x2C,0x1                      
1079  287E          goto   0x007E                          
107A  1C2A          btfss  0x2A,0x0                      
107B  1ABD          btfsc  0x3D,0x5                      
107C  2892          goto   0x0092                          
107D  3040          movlw  0x40                          
107E  2040          call   0x0040                          
107F  20CF          call   0x00CF                          
1080  3009          movlw  0x09                           
1081  18AC          btfsc  0x2C,0x1                      
1082  3019          movlw  0x19                          
1083  00B3          movwf  0x33                          
1084  0823          movf   0x23,W                        
1085  20C4          call   0x00C4                          
1086  08AC          movf   0x2C                          
1087  1903          btfsc  STATUS,Z                       
1088  2898          goto   0x0098                          
1089  1CAC          btfss  0x2C,0x1                      
108A  289C          goto   0x009C                          
108B  1FBD          btfss  0x3D,0x7                      
108C  2892          goto   0x0092                          
108D  3001          movlw  0x01                           
108E  00B3          movwf  0x33                          
108F  0824          movf   0x24,W                        
1090  2040          call   0x0040                          
1091  2898          goto   0x0098                          
1092  3002          movlw  0x02                           
1093  00B3          movwf  0x33                          
1094  3020          movlw  0x20                          
1095  2040          call   0x0040                          
1096  3009          movlw  0x09                           
1097  2899          goto   0x0099                          
1098  300D          movlw  0x0D                           
1099  00B3          movwf  0x33                          
109A  0824          movf   0x24,W                        
109B  20C4          call   0x00C4                          
109C  18F0          btfsc  0x70,0x1                      
109D  3400          retlw 0x00
109E  20D7          call   0x00D7                          
109F  1903          btfsc  STATUS,Z                       
10A0  14F0          bsf    0x70,0x1                      
10A1  3400          retlw 0x00
10A2  08AC          movf   0x2C                          
10A3  1D03          btfss  STATUS,Z                       
10A4  2876          goto   0x0076                          
10A5  082A          movf   0x2A,W                        
10A6  393F          andlw  0x3F                          
10A7  3010          movlw  0x10                          
10A8  1903          btfsc  STATUS,Z                       
10A9  2040          call   0x0040                          
10AA  3000          movlw  0x00                           
10AB  00B3          movwf  0x33                          
10AC  082A          movf   0x2A,W                        
10AD  2040          call   0x0040                          
10AE  3001          movlw  0x01                           
10AF  00B3          movwf  0x33                          
10B0  0823          movf   0x23,W                        
10B1  2040          call   0x0040                          
10B2  204D          call   0x004D                          
10B3  3005          movlw  0x05                           
10B4  00B3          movwf  0x33                          
10B5  0824          movf   0x24,W                        
10B6  2040          call   0x0040                          
10B7  204D          call   0x004D                          
10B8  092A          comf   0x2A,W                        
10B9  393F          andlw  0x3F                          
10BA  1D03          btfss  STATUS,Z                       
10BB  3400          retlw 0x00
10BC  300C          movlw  0x0C                           
10BD  00B3          movwf  0x33                          
10BE  082B          movf   0x2B,W                        
10BF  20C4          call   0x00C4                          
10C0  3002          movlw  0x02                           
10C1  00B3          movwf  0x33                          
10C2  3000          movlw  0x00                           
10C3  2840          goto   0x0040                          
10C4  2040          call   0x0040                          
10C5  083B          movf   0x3B,W                        
10C6  00F8          movwf  0x78                          
10C7  205C          call   0x005C                          
10C8  2039          call   0x0039                          
10C9  1803          btfsc  STATUS,C                       
10CA  3400          retlw 0x00
10CB  0BF8          decfsz 0x78,f                          
10CC  28C7          goto   0xC7                          
10CD  10F0          bcf    0x70,0x1                      
10CE  3400          retlw 0x00
10CF  3000          movlw  0x00                           
10D0  00B3          movwf  0x33                          
10D1  082A          movf   0x2A,W                        
10D2  2040          call   0x0040                          
10D3  3004          movlw  0x04                           
10D4  00B3          movwf  0x33                          
10D5  082B          movf   0x2B,W                        
10D6  2840          goto   0x0040                          
10D7  3002          movlw  0x02                           
10D8  00B3          movwf  0x33                          
10D9  3002          movlw  0x02                           
10DA  182C          btfsc  0x2C,0x0                      
10DB  3003          movlw  0x03                           
10DC  18AC          btfsc  0x2C,0x1                      
10DD  3004          movlw  0x04                           
10DE  192C          btfsc  0x2C,0x2                      
10DF  3008          movlw  0x08                           
10E0  2040          call   0x0040                          
10E1  20CF          call   0x00CF                          
10E2  1533          bsf    0x33,0x2                      
10E3  1C2A          btfss  0x2A,0x0                      
10E4  1CAC          btfss  0x2C,0x1                      
10E5  28E8          goto   0x00E8                          
10E6  1BBD          btfsc  0x3D,0x7                      
10E7  1733          bsf    0x33,0x6                      
10E8  2047          call   0x0047                          
10E9  00A1          movwf  0x21                          
10EA  00A0          movwf  0x20                          
10EB  1A3D          btfsc  0x3D,0x4                      
10EC  28EF          goto   0x00EF                          
10ED  18AC          btfsc  0x2C,0x1                      
10EE  28F4          goto   0x00F4                          
10EF  1133          bcf    0x33,0x2                      
10F0  1333          bcf    0x33,0x6                      
10F1  2047          call   0x0047                          
10F2  00A0          movwf  0x20                          
10F3  2858          goto   0x0058                          
10F4  30FF          movlw  0xFF                          
10F5  00A1          movwf  0x21                          
10F6  1F20          btfss  0x20,0x6                      
10F7  1121          bcf    0x21,0x2                      
10F8  1FA0          btfss  0x20,0x7                      
10F9  10A1          bcf    0x21,0x1                      
10FA  30C0          movlw  0xC0                          
10FB  04A0          iorwf  0x20                          
10FC  2858          goto   0x0058                          
10FD  3002          movlw  0x02                           
10FE  00AE          movwf  0x2E                          
10FF  2064          call   0x0064                          
1100  3014          movlw  0x14                          
1101  2060          call   0x0060                          
1102  1086          bcf    PORTB,0x1                       
1103  300C          movlw  0x0C                           
1104  0067          tris   PORTC
1105  1488          bsf    PORTD,0x1                       
1106  1406          bsf    PORTB,0x0                       
1107  1407          bsf    PORTC,0x0                       
1108  17AE          bsf    0x2E,0x7                      
1109  2064          call   0x0064                          
110A  3014          movlw  0x14                          
110B  2860          goto   0x0060                          
110C  1987          btfsc  PORTC,0x3                       
110D  1403          bsf    STATUS,C                       
110E  3400          retlw 0x00
110F  1607          bsf    PORTC,0x4                       
1110  1207          bcf    PORTC,0x4                       
1111  3400          retlw 0x00
1112  0E32          swapf  0x32,W                        
1113  39F0          andlw  0xF0                          
1114  1833          btfsc  0x33,0x0                      
1115  3804          iorlw  0x04                           
1116  18B3          btfsc  0x33,0x1                      
1117  3808          iorlw  0x08                           
1118  1933          btfsc  0x33,0x2                      
1119  3802          iorlw  0x02                           
111A  3801          iorlw  0x01                           
111B  0086          movwf  PORTB
111C  3002          movlw  0x02                           
111D  1AB2          btfsc  0x32,0x5                      
111E  3804          iorlw  0x04                           
111F  1BB2          btfsc  0x32,0x7                      
1120  3808          iorlw  0x08                           
1121  1B33          btfsc  0x33,0x6                      
1122  3801          iorlw  0x01                           
1123  0088          movwf  PORTD
1124  3000          movlw  0x00                           
1125  1B32          btfsc  0x32,0x6                      
1126  3801          iorlw  0x01                           
1127  1A32          btfsc  0x32,0x4                      
1128  3804          iorlw  0x04                           
1129  0089          movwf  PORTE
112A  1487          bsf    PORTC,0x1                       
112B  1087          bcf    PORTC,0x1                       
112C  1DB3          btfss  0x33,0x3                      
112D  3400          retlw 0x00
112E  1006          bcf    PORTB,0x0                       
112F  3002          movlw  0x02                           
1130  1AB3          btfsc  0x33,0x5                      
1131  083A          movf   0x3A,W                        
1132  1A33          btfsc  0x33,0x4                      
1133  2060          call   0x0060                          
1134  1406          bsf    PORTB,0x0                       
1135  3400          retlw 0x00
1136  1086          bcf    PORTB,0x1                       
1137  1933          btfsc  0x33,0x2                      
1138  1486          bsf    PORTB,0x1                       
1139  1008          bcf    PORTD,0x0                       
113A  1B33          btfsc  0x33,0x6                      
113B  1408          bsf    PORTD,0x0                       
113C  1683          bsf    STATUS,RP0                       
113D  30F0          movlw  0xF0                          
113E  0086          movwf  PORTB
113F  300C          movlw  0x0C                           
1140  0088          movwf  PORTD
1141  3005          movlw  0x05                           
1142  0089          movwf  PORTE
1143  1283          bcf    STATUS,RP0                       
1144  1007          bcf    PORTC,0x0                       
1145  0000          nop                                  
1146  0E06          swapf  PORTB,W                         
1147  390F          andlw  0x0F                           
1148  1909          btfsc  PORTE,0x2                       
1149  3810          iorlw  0x10                          
114A  1908          btfsc  PORTD,0x2                       
114B  3820          iorlw  0x20                          
114C  1809          btfsc  PORTE,0x0                       
114D  3840          iorlw  0x40                          
114E  1988          btfsc  PORTD,0x3                       
114F  3880          iorlw  0x80                          
1150  1407          bsf    PORTC,0x0                       
1151  1683          bsf    STATUS,RP0                       
1152  0186          clrf   PORTB
1153  0188          clrf   PORTD
1154  0189          clrf   PORTE
1155  1283          bcf    STATUS,RP0                       
1156  0008          return                               
1157  3004          movlw  0x04                           
1158  00AE          movwf  0x2E                          
1159  142D          bsf    0x2D,0x0                      
115A  2064          call   0x0064                          
115B  3014          movlw  0x14                          
115C  2060          call   0x0060                          
115D  1107          bcf    PORTC,0x2                       
115E  1683          bsf    STATUS,RP0                       
115F  3020          movlw  0x20                          
1160  0087          movwf  PORTC
1161  3002          movlw  0x02                           
1162  0086          movwf  PORTB
1163  300A          movlw  0x0A                           
1164  0088          movwf  PORTD
1165  1283          bcf    STATUS,RP0                       
1166  1686          bsf    PORTB,0x5                       
1167  3018          movlw  0x18                          
1168  0087          movwf  PORTC
1169  17AE          bsf    0x2E,0x7                      
116A  2064          call   0x0064                          
116B  3014          movlw  0x14                          
116C  2860          goto   0x0060                          
116D  1A87          btfsc  PORTC,0x5                       
116E  1403          bsf    STATUS,C                       
116F  3400          retlw 0x00
1170  1406          bsf    PORTB,0x0                       
1171  1006          bcf    PORTB,0x0                       
1172  3400          retlw 0x00
1173  3018          movlw  0x18                          
1174  1833          btfsc  0x33,0x0                      
1175  3802          iorlw  0x02                           
1176  18B3          btfsc  0x33,0x1                      
1177  3801          iorlw  0x01                           
1178  1933          btfsc  0x33,0x2                      
1179  3804          iorlw  0x04                           
117A  0087          movwf  PORTC
117B  3000          movlw  0x00                           
117C  1832          btfsc  0x32,0x0                      
117D  3802          iorlw  0x02                           
117E  1AB2          btfsc  0x32,0x5                      
117F  3801          iorlw  0x01                           
1180  1A32          btfsc  0x32,0x4                      
1181  3808          iorlw  0x08                           
1182  0085          movwf PORTA
1183  3020          movlw  0x20                          
1184  1932          btfsc  0x32,0x2                      
1185  3804          iorlw  0x04                           
1186  18B2          btfsc  0x32,0x1                      
1187  3808          iorlw  0x08                           
1188  1B33          btfsc  0x33,0x6                      
1189  3810          iorlw  0x10                          
118A  0086          movwf  PORTB
118B  3000          movlw  0x00                           
118C  1BB2          btfsc  0x32,0x7                      
118D  3810          iorlw  0x10                          
118E  1B32          btfsc  0x32,0x6                      
118F  3880          iorlw  0x80                          
1190  19B2          btfsc  0x32,0x3                      
1191  3840          iorlw  0x40                          
1192  0088          movwf  PORTD
1193  1787          bsf    PORTC,0x7                       
1194  1387          bcf    PORTC,0x7                       
1195  1DB3          btfss  0x33,0x3                      
1196  3400          retlw 0x00
1197  1187          bcf    PORTC,0x3                       
1198  3002          movlw  0x02                           
1199  1AB3          btfsc  0x33,0x5                      
119A  083A          movf   0x3A,W                        
119B  1A33          btfsc  0x33,0x4                      
119C  2060          call   0x0060                          
119D  1587          bsf    PORTC,0x3                       
119E  3400          retlw 0x00
119F  1107          bcf    PORTC,0x2                       
11A0  1933          btfsc  0x33,0x2                      
11A1  1507          bsf    PORTC,0x2                       
11A2  1206          bcf    PORTB,0x4                       
11A3  1B33          btfsc  0x33,0x6                      
11A4  1606          bsf    PORTB,0x4                       
11A5  1683          bsf    STATUS,RP0                       
11A6  300E          movlw  0x0E                           
11A7  0086          movwf  PORTB
11A8  30DA          movlw  0xDA                          
11A9  0088          movwf  PORTD
11AA  302B          movlw  0x2B                          
11AB  0085          movwf PORTA
11AC  1283          bcf    STATUS,RP0                       
11AD  1207          bcf    PORTC,0x4                       
11AE  01B2          clrf   0x32                          
11AF  1A08          btfsc  PORTD,0x4                       
11B0  17B2          bsf    0x32,0x7                      
11B1  1B88          btfsc  PORTD,0x7                       
11B2  1732          bsf    0x32,0x6                      
11B3  1805          btfsc  PORTA,0x0                       
11B4  16B2          bsf    0x32,0x5                      
11B5  1985          btfsc  PORTA,0x3                       
11B6  1632          bsf    0x32,0x4                      
11B7  1B08          btfsc  PORTD,0x6                       
11B8  15B2          bsf    0x32,0x3                      
11B9  1906          btfsc  PORTB,0x2                       
11BA  1532          bsf    0x32,0x2                      
11BB  1986          btfsc  PORTB,0x3                       
11BC  14B2          bsf    0x32,0x1                      
11BD  1885          btfsc  PORTA,0x1                       
11BE  1432          bsf    0x32,0x0                      
11BF  1607          bsf    PORTC,0x4                       
11C0  1683          bsf    STATUS,RP0                       
11C1  3002          movlw  0x02                           
11C2  0086          movwf  PORTB
11C3  300A          movlw  0x0A                           
11C4  0088          movwf  PORTD
11C5  3020          movlw  0x20                          
11C6  0085          movwf  PORTA
11C7  1283          bcf    STATUS,RP0                       
11C8  0832          movf   0x32,W                        
11C9  0008          return                               
11CA  3004          movlw  0x04                           
11CB  00AE          movwf  0x2E                          
11CC  142D          bsf    0x2D,0x0                      
11CD  2064          call   0x0064                          
11CE  3014          movlw  0x14                          
11CF  2060          call   0x0060                          
11D0  1086          bcf    PORTB,0x1                       
11D1  3012          movlw  0x12                          
11D2  0067          tris   PORTC
11D3  3041          movlw  0x41                          
11D4  0087          movwf  PORTC
11D5  3022          movlw  0x22                          
11D6  0088          movwf  PORTD
11D7  1406          bsf    PORTB,0x0                       
11D8  17AE          bsf    0x2E,0x7                      
11D9  2064          call   0x0064                          
11DA  3014          movlw  0x14                          
11DB  2860          goto   0x0060                          
11DC  1887          btfsc  PORTC,0x1                       
11DD  1403          bsf    STATUS,C                       
11DE  3400          retlw 0x00
11DF  1586          bsf    PORTB,0x3                       
11E0  1186          bcf    PORTB,0x3                       
11E1  3400          retlw 0x00
11E2  3041          movlw  0x41                          
11E3  1833          btfsc  0x33,0x0                      
11E4  3880          iorlw  0x80                          
11E5  0087          movwf  PORTC
11E6  3000          movlw  0x00                           
11E7  18B3          btfsc  0x33,0x1                      
11E8  3804          iorlw  0x04                           
11E9  1832          btfsc  0x32,0x0                      
11EA  3802          iorlw  0x02                           
11EB  1AB2          btfsc  0x32,0x5                      
11EC  3801          iorlw  0x01                           
11ED  1A32          btfsc  0x32,0x4                      
11EE  3808          iorlw  0x08                           
11EF  0085          movwf  PORTA
11F0  3001          movlw  0x01                           
11F1  1933          btfsc  0x33,0x2                      
11F2  3802          iorlw  0x02                           
11F3  1932          btfsc  0x32,0x2                      
11F4  3804          iorlw  0x04                           
11F5  18B2          btfsc  0x32,0x1                      
11F6  3808          iorlw  0x08                           
11F7  1B33          btfsc  0x33,0x6                      
11F8  3820          iorlw  0x20                          
11F9  0086          movwf  PORTB
11FA  3022          movlw  0x22                          
11FB  1BB2          btfsc  0x32,0x7                      
11FC  3810          iorlw  0x10                          
11FD  1B32          btfsc  0x32,0x6                      
11FE  3880          iorlw  0x80                          
11FF  19B2          btfsc  0x32,0x3                      
1200  3840          iorlw  0x40                          
1201  0088          movwf  PORTD
1202  1587          bsf    PORTC,0x3                       
1203  1187          bcf    PORTC,0x3                       
1204  1DB3          btfss  0x33,0x3                      
1205  3400          retlw 0x00
1206  1006          bcf    PORTB,0x0                       
1207  3002          movlw  0x02                           
1208  1AB3          btfsc  0x33,0x5                      
1209  083A          movf   0x3A,W                        
120A  1A33          btfsc  0x33,0x4                      
120B  2060          call   0x0060                          
120C  1406          bsf    PORTB,0x0                       
120D  3400          retlw 0x00
120E  1086          bcf    PORTB,0x1                       
120F  1933          btfsc  0x33,0x2                      
1210  1486          bsf    PORTB,0x1                       
1211  1286          bcf    PORTB,0x5                       
1212  1B33          btfsc  0x33,0x6                      
1213  1686          bsf    PORTB,0x5                       
1214  1683          bsf    STATUS,RP0                       
1215  300C          movlw  0x0C                           
1216  0086          movwf  PORTB
1217  30D0          movlw  0xD0                          
1218  0088          movwf  PORTD
1219  302B          movlw  0x2B                          
121A  0085          movwf  PORTA
121B  1283          bcf    STATUS,RP0                       
121C  1007          bcf    PORTC,0x0                       
121D  01B2          clrf   0x32                          
121E  1A08          btfsc  PORTD,0x4                       
121F  17B2          bsf    0x32,0x7                      
1220  1B88          btfsc  PORTD,0x7                       
1221  1732          bsf    0x32,0x6                      
1222  1805          btfsc  PORTA,0x0                       
1223  16B2          bsf    0x32,0x5                      
1224  1985          btfsc  PORTA,0x3                       
1225  1632          bsf    0x32,0x4                      
1226  1B08          btfsc  PORTD,0x6                       
1227  15B2          bsf    0x32,0x3                      
1228  1906          btfsc  PORTB,0x2                       
1229  1532          bsf    0x32,0x2                      
122A  1986          btfsc  PORTB,0x3                       
122B  14B2          bsf    0x32,0x1                      
122C  1885          btfsc  PORTA,0x1                       
122D  1432          bsf    0x32,0x0                      
122E  1407          bsf    PORTC,0x0                       
122F  1683          bsf    STATUS,RP0                       
1230  3000          movlw  0x00                           
1231  0086          movwf  PORTB
1232  0088          movwf  PORTD
1233  3020          movlw  0x20                          
1234  0085          movwf  PORTA
1235  1283          bcf    STATUS,RP0                       
1236  0832          movf   0x32,W                        
1237  0008          return                               
1238  01AE          clrf   0x2E                          
1239  152D          bsf    0x2D,0x2                      
123A  2064          call   0x0064                          
123B  3014          movlw  0x14                          
123C  2060          call   0x0060                          
123D  1207          bcf    PORTC,0x4                       
123E  3081          movlw  0x81                          
123F  0067          tris   PORTC
1240  3068          movlw  0x68                          
1241  0087          movwf  PORTC
1242  3004          movlw  0x04                           
1243  0088          movwf  PORTD
1244  3004          movlw  0x04                           
1245  0089          movwf  PORTE
1246  17AE          bsf    0x2E,0x7                      
1247  2064          call   0x0064                          
1248  3014          movlw  0x14                          
1249  2860          goto   0x0060                          
124A  1B87          btfsc  PORTC,0x7                       
124B  1403          bsf    STATUS,C                       
124C  3400          retlw 0x00
124D  1506          bsf    PORTB,0x2                       
124E  1106          bcf    PORTB,0x2                       
124F  3400          retlw 0x00
1250  3068          movlw  0x68                          
1251  1933          btfsc  0x33,0x2                      
1252  3810          iorlw  0x10                          
1253  0087          movwf  PORTC
1254  3004          movlw  0x04                           
1255  1BB2          btfsc  0x32,0x7                      
1256  3802          iorlw  0x02                           
1257  1B32          btfsc  0x32,0x6                      
1258  3808          iorlw  0x08                           
1259  0088          movwf  PORTD
125A  3000          movlw  0x00                           
125B  1832          btfsc  0x32,0x0                      
125C  3804          iorlw  0x04                           
125D  1B33          btfsc  0x33,0x6                      
125E  3802          iorlw  0x02                           
125F  0085          movwf  PORTA
1260  3000          movlw  0x00                           
1261  1833          btfsc  0x33,0x0                      
1262  3801          iorlw  0x01                           
1263  18B3          btfsc  0x33,0x1                      
1264  3802          iorlw  0x02                           
1265  1AB2          btfsc  0x32,0x5                      
1266  3880          iorlw  0x80                          
1267  1A32          btfsc  0x32,0x4                      
1268  3840          iorlw  0x40                          
1269  19B2          btfsc  0x32,0x3                      
126A  3820          iorlw  0x20                          
126B  1932          btfsc  0x32,0x2                      
126C  3810          iorlw  0x10                          
126D  18B2          btfsc  0x32,0x1                      
126E  3808          iorlw  0x08                           
126F  0086          movwf  PORTB
1270  1487          bsf    PORTC,0x1                       
1271  1087          bcf    PORTC,0x1                       
1272  1DB3          btfss  0x33,0x3                      
1273  3400          retlw 0x00
1274  1287          bcf    PORTC,0x5                       
1275  3002          movlw  0x02                           
1276  1AB3          btfsc  0x33,0x5                      
1277  083A          movf   0x3A,W                        
1278  1A33          btfsc  0x33,0x4                      
1279  2060          call   0x0060                          
127A  1687          bsf    PORTC,0x5                       
127B  3400          retlw 0x00
127C  1207          bcf    PORTC,0x4                       
127D  1933          btfsc  0x33,0x2                      
127E  1607          bsf    0x07,0x4                       
127F  1085          bcf    PORTA,0x1                       
1280  1B33          btfsc  0x33,0x6                      
1281  1485          bsf    PORTA,0x1                       
1282  1683          bsf    STATUS,RP0                       
1283  30F8          movlw  0xF8                          
1284  0086          movwf  PORTB
1285  300A          movlw  0x0A                           
1286  0088          movwf  PORTD
1287  3024          movlw  0x24                          
1288  0085          movwf  PORTA
1289  1283          bcf    STATUS,RP0                       
128A  1307          bcf    PORTC,0x6                       
128B  0C06          rrf    PORTB,W                         
128C  00B2          movwf  0x32                          
128D  0C32          rrf    0x32,W                        
128E  393E          andlw  0x3E                          
128F  00B2          movwf  0x32                          
1290  1888          btfsc  PORTD,0x1                       
1291  17B2          bsf    0x32,0x7                      
1292  1988          btfsc  PORTD,0x3                       
1293  1732          bsf    0x32,0x6                      
1294  1905          btfsc  PORTA,0x2                       
1295  1432          bsf    0x32,0x0                      
1296  1707          bsf    PORTC,0x6                       
1297  1683          bsf    STATUS,RP0                       
1298  3000          movlw  0x00                           
1299  0086          movwf  PORTB
129A  0088          movwf  PORTD
129B  3020          movlw  0x20                          
129C  0085          movwf  PORTA
129D  1283          bcf    STATUS,RP0                       
129E  0832          movf   0x32,W                        
129F  0008          return                               
12A0  1085          bcf    PORTA,0x1                       
12A1  3004          movlw  0x04                           
12A2  0067          tris   PORTC
12A3  3001          movlw  0x01                           
12A4  00AD          movwf  0x2D                          
12A5  01AE          clrf   0x2E                          
12A6  2064          call   0x0064                          
12A7  3015          movlw  0x15                          
12A8  2060          call   0x0060                          
12A9  1688          bsf    PORTD,0x5                       
12AA  302F          movlw  0x2F                          
12AB  009D          movwf  0x1D                          
12AC  30C9          movlw  0xC9                          
12AD  2060          call   0x0060                          
12AE  1485          bsf    PORTA,0x1                       
12AF  2AB0          goto   0x02B0                         
12B0  2AB1          goto   0x02B1                         
12B1  1085          bcf    PORTA,0x1                       
12B2  3029          movlw  0x29                          
12B3  2060          call   0x0060                          
12B4  3020          movlw  0x20                          
12B5  00B5          movwf  0x35                          
12B6  30AC          movlw  0xAC                          
12B7  236C          call   0x036C                         
12B8  3053          movlw  0x53                          
12B9  236C          call   0x036C                         
12BA  236C          call   0x036C                         
12BB  00B4          movwf  0x34                          
12BC  236C          call   0x036C                         
12BD  0934          comf   0x34,W                        
12BE  3A53          xorlw  0x53                          
12BF  3029          movlw  0x29                          
12C0  18BD          btfsc  0x3D,0x1                      
12C1  1903          btfsc  STATUS,Z                       
12C2  2860          goto   0x0060                          
12C3  03B5          decf   0x35,f                          
12C4  1903          btfsc  STATUS,Z                       
12C5  2860          goto   0x0060                          
12C6  1606          bsf    PORTB,0x4                       
12C7  2AC8          goto   0x02C8                         
12C8  2AC9          goto   0x02C9                         
12C9  1206          bcf    PORTB,0x4                       
12CA  2AB6          goto   0x02B6                         
12CB  14F0          bsf    0x70,0x1                      
12CC  18AC          btfsc  0x2C,0x1                      
12CD  2AE1          goto   0x02E1                         
12CE  183D          btfsc  0x3D,0x0                      
12CF  2AFF          goto   0x02FF                         
12D0  0823          movf   0x23,W                        
12D1  00B5          movwf  0x35                          
12D2  3040          movlw  0x40                          
12D3  182C          btfsc  0x2C,0x0                      
12D4  30C0          movlw  0xC0                          
12D5  2311          call   0x0311                         
12D6  0832          movf   0x32,W                        
12D7  00A0          movwf  0x20                          
12D8  182C          btfsc  0x2C,0x0                      
12D9  3400          retlw 0x00
12DA  0824          movf   0x24,W                        
12DB  00B5          movwf  0x35                          
12DC  3048          movlw  0x48                          
12DD  2311          call   0x0311                         
12DE  0832          movf   0x32,W                        
12DF  00A1          movwf  0x21                          
12E0  3400          retlw 0x00
12E1  1C2A          btfss  0x2A,0x0                      
12E2  1D3D          btfss  0x3D,0x2                      
12E3  2AF6          goto   0x02F6                         
12E4  30AC          movlw  0xAC                          
12E5  236C          call   0x036C                         
12E6  0823          movf   0x23,W                        
12E7  39BF          andlw  0xBF                          
12E8  38A0          iorlw  0xA0                          
12E9  1BBD          btfsc  0x3D,0x7                      
12EA  30A0          movlw  0xA0                          
12EB  236C          call   0x036C                         
12EC  236C          call   0x036C                         
12ED  0823          movf   0x23,W                        
12EE  236C          call   0x036C                         
12EF  252C          call   0x052C                         
12F0  1FBD          btfss  0x3D,0x7                      
12F1  2AF6          goto   0x02F6                         
12F2  30AC          movlw  0xAC                          
12F3  236C          call   0x036C                         
12F4  30A8          movlw  0xA8                          
12F5  2AFA          goto   0x02FA                         
12F6  30AC          movlw  0xAC                          
12F7  236C          call   0x036C                         
12F8  0824          movf   0x24,W                        
12F9  38E0          iorlw  0xE0                          
12FA  236C          call   0x036C                         
12FB  236C          call   0x036C                         
12FC  0824          movf   0x24,W                        
12FD  236C          call   0x036C                         
12FE  2D2C          goto   0x052C                         
12FF  182C          btfsc  0x2C,0x0                      
1300  2AD0          goto   0x02D0                         
1301  3040          movlw  0x40                          
1302  2368          call   0x0368                         
1303  0823          movf   0x23,W                        
1304  236C          call   0x036C                         
1305  3048          movlw  0x48                          
1306  2368          call   0x0368                         
1307  0824          movf   0x24,W                        
1308  236C          call   0x036C                         
1309  092A          comf   0x2A,W                        
130A  393F          andlw  0x3F                          
130B  1D03          btfss  STATUS,Z                       
130C  3400          retlw 0x00
130D  304C          movlw  0x4C                          
130E  2368          call   0x0368                         
130F  236C          call   0x036C                         
1310  2D2C          goto   0x052C                         
1311  00B4          movwf  0x34                          
1312  0935          comf   0x35,W                        
1313  1903          btfsc  STATUS,Z                       
1314  3400          retlw 0x00
1315  0834          movf   0x34,W                        
1316  2368          call   0x0368                         
1317  0835          movf   0x35,W                        
1318  236C          call   0x036C                         
1319  1DBD          btfss  0x3D,0x3                      
131A  2B29          goto   0x0329                         
131B  0835          movf   0x35,W                        
131C  3A7F          xorlw  0x7F                          
131D  1903          btfsc  STATUS,Z                       
131E  2B29          goto   0x0329                         
131F  083B          movf   0x3B,W                        
1320  00F8          movwf  0x78                          
1321  205C          call   0x005C                          
1322  232E          call   0x032E                         
1323  1903          btfsc  STATUS,Z                       
1324  3400          retlw 0x00
1325  0BF8          decfsz 0x78,f                          
1326  2B21          goto   0x0321                         
1327  10F0          bcf    0x70,0x1                      
1328  3400          retlw 0x00
1329  252C          call   0x052C                         
132A  232E          call   0x032E                         
132B  1D03          btfss  STATUS,Z                       
132C  10F0          bcf    0x70,0x1                      
132D  3400          retlw 0x00
132E  0834          movf   0x34,W                        
132F  3A60          xorlw  0x60                          
1330  2368          call   0x0368                         
1331  236C          call   0x036C                         
1332  0635          xorwf  0x35,W                        
1333  3AFF          xorlw  0xFF                          
1334  3400          retlw 0x00
1335  30AC          movlw  0xAC                          
1336  236C          call   0x036C                         
1337  3080          movlw  0x80                          
1338  236C          call   0x036C                         
1339  236C          call   0x036C                         
133A  236C          call   0x036C                         
133B  083A          movf   0x3A,W                        
133C  2060          call   0x0060                          
133D  1485          bsf    PORTA,0x1                       
133E  2B3F          goto   0x033F                         
133F  2B40          goto   0x0340                         
1340  1085          bcf    PORTA,0x1                       
1341  3400          retlw 0x00
1342  3028          movlw  0x28                          
1343  182C          btfsc  0x2C,0x0                      
1344  30A8          movlw  0xA8                          
1345  192C          btfsc  0x2C,0x2                      
1346  3038          movlw  0x38                          
1347  1CAC          btfss  0x2C,0x1                      
1348  2B52          goto   0x0352                         
1349  3058          movlw  0x58                          
134A  236C          call   0x036C                         
134B  3008          movlw  0x08                           
134C  1C2A          btfss  0x2A,0x0                      
134D  1FBD          btfss  0x3D,0x7                      
134E  3000          movlw  0x00                           
134F  236C          call   0x036C                         
1350  236C          call   0x036C                         
1351  2B53          goto   0x0353                         
1352  2368          call   0x0368                         
1353  236C          call   0x036C                         
1354  00A1          movwf  0x21                          
1355  00A0          movwf  0x20                          
1356  1A3D          btfsc  0x3D,0x4                      
1357  2B5A          goto   0x035A                         
1358  18AC          btfsc  0x2C,0x1                      
1359  2B65          goto   0x0365                         
135A  3020          movlw  0x20                          
135B  182C          btfsc  0x2C,0x0                      
135C  30A0          movlw  0xA0                          
135D  18AC          btfsc  0x2C,0x1                      
135E  3050          movlw  0x50                          
135F  192C          btfsc  0x2C,0x2                      
1360  3030          movlw  0x30                          
1361  2368          call   0x0368                         
1362  236C          call   0x036C                         
1363  00A0          movwf  0x20                          
1364  3400          retlw 0x00
1365  09A0          comf   0x20,f                          
1366  20F4          call   0x00F4                          
1367  2853          goto   0x0053                          
1368  236C          call   0x036C                         
1369  082B          movf   0x2B,W                        
136A  236C          call   0x036C                         
136B  082A          movf   0x2A,W                        
136C  00B2          movwf  0x32                          
136D  3008          movlw  0x08                           
136E  00B3          movwf  0x33                          
136F  1286          bcf    PORTB,0x5                       
1370  1BB2          btfsc  0x32,0x7                      
1371  1686          bsf    PORTB,0x5                       
1372  1606          bsf    PORTB,0x4                       
1373  1003          bcf    STATUS,C                       
1374  1907          btfsc  PORTC,0x2                       
1375  1403          bsf    STATUS,C                       
1376  0DB2          rlf    0x32,f                          
1377  1206          bcf    PORTB,0x4                       
1378  0BB3          decfsz 0x33,f                          
1379  2B6F          goto   0x036F                         
137A  0932          comf   0x32,W                        
137B  0008          return                               
137C  3024          movlw  0x24                          
137D  1B3D          btfsc  0x3D,0x6                      
137E  3022          movlw  0x22                          
137F  0066          tris   PORTB
1380  01AD          clrf   0x2D                          
1381  3008          movlw  0x08                           
1382  00AE          movwf  0x2E                          
1383  2064          call   0x0064                          
1384  0186          clrf   PORTB
1385  3014          movlw  0x14                          
1386  2060          call   0x0060                          
1387  17AE          bsf    0x2E,0x7                      
1388  2064          call   0x0064                          
1389  1706          bsf    PORTB,0x6                       
138A  1486          bsf    PORTB,0x1                       
138B  1086          bcf    PORTB,0x1                       
138C  1486          bsf    PORTB,0x1                       
138D  1086          bcf    PORTB,0x1                       
138E  1486          bsf    PORTB,0x1                       
138F  1086          bcf    PORTB,0x1                       
1390  1486          bsf    PORTB,0x1                       
1391  1086          bcf    PORTB,0x1                       
1392  3014          movlw  0x14                          
1393  2860          goto   0x0060                          
1394  1B3D          btfsc  0x3D,0x6                      
1395  2B99          goto   0x0399                         
1396  1486          bsf    PORTB,0x1                       
1397  1086          bcf    PORTB,0x1                       
1398  3400          retlw 0x00
1399  239C          call   0x039C                         
139A  239C          call   0x039C                         
139B  239C          call   0x039C                         
139C  1506          bsf    PORTB,0x2                       
139D  1106          bcf    PORTB,0x2                       
139E  1506          bsf    PORTB,0x2                       
139F  1106          bcf    PORTB,0x2                       
13A0  1506          bsf    PORTB,0x2                       
13A1  1106          bcf    PORTB,0x2                       
13A2  1506          bsf    PORTB,0x2                       
13A3  1106          bcf    PORTB,0x2                       
13A4  3400          retlw 0x00
13A5  00B2          movwf  0x32                          
13A6  304C          movlw  0x4C                          
13A7  00B3          movwf  0x33                          
13A8  3008          movlw  0x08                           
13A9  00B4          movwf  0x34                          
13AA  3040          movlw  0x40                          
13AB  0086          movwf  PORTB
13AC  2394          call   0x0394                         
13AD  3040          movlw  0x40                          
13AE  0086          movwf  PORTB
13AF  1BB2          btfsc  0x32,0x7                      
13B0  1586          bsf    PORTB,0x3                       
13B1  1BB3          btfsc  0x33,0x7                      
13B2  1606          bsf    PORTB,0x4                       
13B3  1003          bcf    STATUS,C                       
13B4  1A86          btfsc  PORTB,0x5                       
13B5  1403          bsf    STATUS,C                       
13B6  0DB2          rlf    0x32,f                          
13B7  0DB3          rlf    0x33,f                          
13B8  2394          call   0x0394                         
13B9  0BB4          decfsz 0x34,f                          
13BA  2BAD          goto   0x03AD                         
13BB  3040          movlw  0x40                          
13BC  0086          movwf  PORTB
13BD  2394          call   0x0394                         
13BE  2394          call   0x0394                         
13BF  0932          comf   0x32,W                        
13C0  0008          return                               
13C1  23A5          call   0x03A5                         
13C2  082B          movf   0x2B,W                        
13C3  00B2          movwf  0x32                          
13C4  301C          movlw  0x1C                          
13C5  1C2C          btfss  0x2C,0x0                      
13C6  23A7          call   0x03A7                         
13C7  082A          movf   0x2A,W                        
13C8  00B2          movwf  0x32                          
13C9  300C          movlw  0x0C                           
13CA  2BA7          goto   0x03A7                         
13CB  01A1          clrf   0x21                          
13CC  1D2C          btfss  0x2C,0x2                      
13CD  2BE9          goto   0x03E9                         
13CE  3008          movlw  0x08                           
13CF  23A5          call   0x03A5                         
13D0  082A          movf   0x2A,W                        
13D1  00B2          movwf  0x32                          
13D2  300C          movlw  0x0C                           
13D3  23A7          call   0x03A7                         
13D4  01B2          clrf   0x32                          
13D5  3078          movlw  0x78                          
13D6  23A7          call   0x03A7                         
13D7  01B2          clrf   0x32                          
13D8  307C          movlw  0x7C                          
13D9  23A7          call   0x03A7                         
13DA  00A1          movwf  0x21                          
13DB  3008          movlw  0x08                           
13DC  23A5          call   0x03A5                         
13DD  082A          movf   0x2A,W                        
13DE  00B2          movwf  0x32                          
13DF  300C          movlw  0x0C                           
13E0  23A7          call   0x03A7                         
13E1  01B2          clrf   0x32                          
13E2  3068          movlw  0x68                          
13E3  23A7          call   0x03A7                         
13E4  01B2          clrf   0x32                          
13E5  306C          movlw  0x6C                          
13E6  23A7          call   0x03A7                         
13E7  00A0          movwf  0x20                          
13E8  3400          retlw 0x00
13E9  1CAC          btfss  0x2C,0x1                      
13EA  2C01          goto   0x0401                         
13EB  3004          movlw  0x4                           
13EC  23A5          call   0x03A5                         
13ED  01B2          clrf   0x32                          
13EE  3078          movlw  0x78                          
13EF  23A7          call   0x03A7                         
13F0  01B2          clrf   0x32                          
13F1  307C          movlw  0x7C                          
13F2  23A7          call   0x03A7                         
13F3  00A1          movwf  0x21                          
13F4  00A0          movwf  0x20                          
13F5  1E3D          btfss  0x3D,0x4                      
13F6  2B65          goto   0x0365                         
13F7  3004          movlw  0x4                           
13F8  23A5          call   0x03A5                         
13F9  01B2          clrf   0x32                          
13FA  3068          movlw  0x68                          
13FB  23A7          call   0x03A7                         
13FC  01B2          clrf   0x32                          
13FD  306C          movlw  0x6C                          
13FE  23A7          call   0x03A7                         
13FF  00A0          movwf  0x20                          
1400  3400          retlw 0x00
1401  3002          movlw  0x02                           
1402  182C          btfsc  0x2C,0x0                      
1403  3003          movlw  0x03                           
1404  23C1          call   0x03C1                         
1405  01B2          clrf   0x32                          
1406  3078          movlw  0x78                          
1407  23A7          call   0x03A7                         
1408  01B2          clrf   0x32                          
1409  307C          movlw  0x7C                          
140A  23A7          call   0x03A7                         
140B  00A1          movwf  0x21                          
140C  01B2          clrf   0x32                          
140D  3068          movlw  0x68                          
140E  23A7          call   0x03A7                         
140F  01B2          clrf   0x32                          
1410  306C          movlw  0x6C                          
1411  23A7          call   0x03A7                         
1412  00A0          movwf  0x20                          
1413  3400          retlw 0x00
1414  14F0          bsf    0x70,0x1                      
1415  18AC          btfsc  0x2C,0x1                      
1416  2C38          goto   0x0438                         
1417  3010          movlw  0x10                          
1418  182C          btfsc  0x2C,0x0                      
1419  3011          movlw  0x11                          
141A  23C1          call   0x03C1                         
141B  0823          movf   0x23,W                        
141C  00B2          movwf  0x32                          
141D  3000          movlw  0x00                           
141E  2424          call   0x0424                         
141F  182C          btfsc  0x2C,0x0                      
1420  3400          retlw 0x00
1421  0824          movf   0x24,W                        
1422  00B2          movwf  0x32                          
1423  3010          movlw  0x10                          
1424  00B5          movwf  0x35                          
1425  302C          movlw  0x2C                          
1426  23A7          call   0x03A7                         
1427  01B2          clrf   0x32                          
1428  3064          movlw  0x64                          
1429  0435          iorwf  0x35,W                        
142A  23A7          call   0x03A7                         
142B  01B2          clrf   0x32                          
142C  306C          movlw  0x6C                          
142D  0435          iorwf  0x35,W                        
142E  23A7          call   0x03A7                         
142F  083B          movf   0x3B,W                        
1430  00F8          movwf  0x78                          
1431  205C          call   0x005C                          
1432  1A86          btfsc  PORTB,0x5                       
1433  3400          retlw 0x00
1434  0BF8          decfsz 0x78,f                          
1435  2C31          goto   0x0431                         
1436  10F0          bcf    0x70,0x1                      
1437  3400          retlw 0x00
1438  3040          movlw  0x40                          
1439  23A5          call   0x03A5                         
143A  0823          movf   0x23,W                        
143B  00B2          movwf  0x32                          
143C  302C          movlw  0x2C                          
143D  23A7          call   0x03A7                         
143E  01B2          clrf   0x32                          
143F  3064          movlw  0x64                          
1440  23A7          call   0x03A7                         
1441  301E          movlw  0x1E                          
1442  2060          call   0x0060                          
1443  01B2          clrf   0x32                          
1444  306C          movlw  0x6C                          
1445  23A7          call   0x03A7                         
1446  301E          movlw  0x1E                          
1447  2060          call   0x0060                          
1448  3020          movlw  0x20                          
1449  23A5          call   0x03A5                         
144A  0824          movf   0x24,W                        
144B  00B2          movwf  0x32                          
144C  302C          movlw  0x2C                          
144D  23A7          call   0x03A7                         
144E  01B2          clrf   0x32                          
144F  3064          movlw  0x64                          
1450  23A7          call   0x03A7                         
1451  01B2          clrf   0x32                          
1452  306C          movlw  0x6C                          
1453  23A7          call   0x03A7                         
1454  301E          movlw  0x1E                          
1455  2860          goto   0x0060                          
1456  3080          movlw  0x80                          
1457  23A5          call   0x03A5                         
1458  01B2          clrf   0x32                          
1459  3064          movlw  0x64                          
145A  23A7          call   0x03A7                         
145B  01B2          clrf   0x32                          
145C  306C          movlw  0x6C                          
145D  23A7          call   0x03A7                         
145E  01B2          clrf   0x32                          
145F  304C          movlw  0x4C                          
1460  23A7          call   0x03A7                         
1461  083A          movf   0x3A,W                        
1462  2860          goto   0x0060                          
1463  01AD          clrf   0x2D                          
1464  3000          movlw  0x0                           
1465  1D76          btfss  0x76,0x2                      
1466  3002          movlw  0x2                           
1467  00AE          movwf  0x2E                          
1468  2064          call   0x0064                          
1469  3014          movlw  0x14                          
146A  2060          call   0x0060                          
146B  0187          clrf   PORTC
146C  300C          movlw  0x0C                           
146D  0067          tris   PORTC
146E  1D76          btfss  0x76,0x2                      
146F  2C79          goto   0x0479                         
1470  1683          bsf    STATUS,RP0                       
1471  30F0          movlw  0xF0                          
1472  0086          movwf  PORTB
1473  300C          movlw  0x0C                           
1474  0088          movwf  PORTD
1475  3005          movlw  0x05                           
1476  0089          movwf  PORTE
1477  1283          bcf    STATUS,RP0                       
1478  2C7F          goto   0x047F                         
1479  1683          bsf    STATUS,RP0                       
147A  3000          movlw  0x00                           
147B  0086          movwf  PORTB
147C  0088          movwf  PORTD
147D  0089          movwf  PORTE
147E  1283          bcf    STATUS,RP0                       
147F  3002          movlw  0x02                           
1480  0088          movwf  PORTD
1481  3021          movlw  0x21                          
1482  0087          movwf  PORTC
1483  300C          movlw  0x0C                           
1484  08AC          movf   0x2C                          
1485  1D03          btfss  STATUS,Z                       
1486  3000          movlw  0x00                           
1487  1D76          btfss  0x76,0x2                      
1488  300E          movlw  0x0E                           
1489  0086          movwf  PORTB
148A  17AE          bsf    0x2E,0x7                      
148B  2064          call   0x0064                          
148C  3014          movlw  0x14                          
148D  2060          call   0x0060                          
148E  082A          movf   0x2A,W                        
148F  00B2          movwf  0x32                          
1490  082B          movf   0x2B,W                        
1491  00B3          movwf  0x33                          
1492  0833          movf   0x33,W                        
1493  0432          iorwf  0x32,W                        
1494  1903          btfsc  STATUS,Z                       
1495  3400          retlw 0x00
1496  1487          bsf    PORTC,0x1                       
1497  1087          bcf    PORTC,0x1                       
1498  1487          bsf    PORTC,0x1                       
1499  1087          bcf    PORTC,0x1                       
149A  3001          movlw  0x01                           
149B  02B2          subwf  0x32                          
149C  1C03          btfss  STATUS,C                       
149D  03B3          decf   0x33,f                          
149E  2C92          goto   0x0492                         
149F  1487          bsf    PORTC,0x1                       
14A0  1087          bcf    PORTC,0x1                       
14A1  3400          retlw 0x00
14A2  14F0          bsf    0x70,0x1                      
14A3  08AC          movf   0x2C,f                          
14A4  1903          btfsc  STATUS,Z                       
14A5  2CB5          goto   0x04B5                         
14A6  1406          bsf    PORTB,0x0                       
14A7  1823          btfsc  0x23,0x0                      
14A8  2CAD          goto   0x04AD                         
14A9  1007          bcf    PORTC,0x0                       
14AA  0000          nop                                  
14AB  1407          bsf    PORTC,0x0                       
14AC  252C          call   0x052C                         
14AD  1186          bcf    PORTB,0x3                       
14AE  1106          bcf    PORTB,0x2                       
14AF  18A3          btfsc  0x23,0x1                      
14B0  3400          retlw 0x00
14B1  1007          bcf    PORTC,0x0                       
14B2  0000          nop                                  
14B3  1407          bsf    PORTC,0x0                       
14B4  2D2C          goto   0x052C                         
14B5  0E23          swapf  0x23,W                        
14B6  24BA          call   0x04BA                         
14B7  1487          bsf    PORTC,0x1                       
14B8  1087          bcf    PORTC,0x1                       
14B9  0E24          swapf  0x24,W                        
14BA  00B2          movwf  0x32                          
14BB  39F0          andlw  0xF0                          
14BC  380E          iorlw  0x0E                           
14BD  0086          movwf  PORTB
14BE  3002          movlw  0x02                           
14BF  18B2          btfsc  0x32,0x1                      
14C0  3804          iorlw  0x04                           
14C1  19B2          btfsc  0x32,0x3                      
14C2  3808          iorlw  0x08                           
14C3  0088          movwf  PORTD
14C4  3000          movlw  0x00                           
14C5  1932          btfsc  0x32,0x2                      
14C6  3801          iorlw  0x01                           
14C7  1832          btfsc  0x32,0x0                      
14C8  3804          iorlw  0x04                           
14C9  0089          movwf  PORTE
14CA  1007          bcf    PORTC,0x0                       
14CB  0000          nop                                  
14CC  1407          bsf    PORTC,0x0                       
14CD  083B          movf   0x3B,W                        
14CE  00F8          movwf  0x78                          
14CF  205C          call   0x005C                          
14D0  1987          btfsc  PORTC,0x3                       
14D1  3400          retlw 0x00
14D2  0BF8          decfsz 0x78,f                          
14D3  2CCF          goto   0x04CF                         
14D4  10F0          bcf    0x70,0x1                      
14D5  3400          retlw 0x00
14D6  3001          movlw  0x01                           
14D7  0086          movwf  PORTB
14D8  083A          movf   0x3A,W                        
14D9  1007          bcf    PORTC,0x0                       
14DA  1FBB          btfss  0x3B,0x7                      
14DB  2060          call   0x0060                          
14DC  1BBB          btfsc  0x3B,0x7                      
14DD  205C          call   0x005C                          
14DE  1407          bsf    PORTC,0x0                       
14DF  3400          retlw 0x00
14E0  24EB          call   0x04EB                         
14E1  00A0          movwf  0x20                          
14E2  08AC          movf   0x2C                          
14E3  1D03          btfss  STATUS,Z                       
14E4  2CE9          goto   0x04E9                         
14E5  1487          bsf    PORTC,0x1                       
14E6  1087          bcf    PORTC,0x1                       
14E7  24EB          call   0x04EB                         
14E8  00A1          movwf  0x21                          
14E9  2058          call   0x0058                          
14EA  2853          goto   0x0053                          
14EB  0E06          swapf  PORTB,W                         
14EC  390F          andlw  0x0F                           
14ED  00B2          movwf  0x32                          
14EE  1909          btfsc  PORTE,0x2                       
14EF  1632          bsf    0x32,0x4                      
14F0  1908          btfsc  PORTD,0x2                       
14F1  16B2          bsf    0x32,0x5                      
14F2  1809          btfsc  PORTE,0x0                       
14F3  1732          bsf    0x32,0x6                      
14F4  1988          btfsc  PORTD,0x3                       
14F5  17B2          bsf    0x32,0x7                      
14F6  0832          movf   0x32,W                        
14F7  0008          return                               
14F8  1071          bcf    0x71,0x0                      
14F9  1683          bsf    STATUS,RP0                       
14FA  302A          movlw  0x2A                          
14FB  0085          movwf  PORTA
14FC  30DF          movlw  0xDF                          
14FD  0086          movwf  PORTB
14FE  307F          movlw  0x7F                          
14FF  0087          movwf  PORTC
1500  30EE          movlw  0xEE                          
1501  0088          movwf  PORTD
1502  3005          movlw  0x05                           
1503  0089          movwf  PORTE
1504  1283          bcf    STATUS,RP0                       
1505  1686          bsf    PORTB,0x5                       
1506  1408          bsf    PORTD,0x0                       
1507  1787          bsf    PORTC,0x7                       
1508  3001          movlw  0x01                           
1509  00AD          movwf  0x2D                          
150A  00AE          movwf  0x2E                          
150B  2064          call   0x0064                          
150C  30C9          movlw  0xC9                          
150D  2060          call   0x0060                          
150E  254E          call   0x054E                         
150F  3029          movlw  0x29                          
1510  2060          call   0x0060                          
1511  30AC          movlw  0xAC                          
1512  2571          call   0x0571                         
1513  3053          movlw  0x53                          
1514  2571          call   0x0571                         
1515  2571          call   0x0571                         
1516  3029          movlw  0x29                          
1517  2860          goto   0x0060                          
1518  14F0          bsf    0x70,0x1                      
1519  18AC          btfsc  0x2C,0x1                      
151A  2D26          goto   0x0526                         
151B  01B4          clrf   0x34                          
151C  0823          movf   0x23,W                        
151D  2532          call   0x0532                         
151E  0832          movf   0x32,W                        
151F  00A0          movwf  0x20                          
1520  17B4          bsf    0x34,0x7                      
1521  0824          movf   0x24,W                        
1522  2532          call   0x0532                         
1523  0832          movf   0x32,W                        
1524  00A1          movwf  0x21                          
1525  3400          retlw 0x00
1526  30AC          movlw  0xAC                          
1527  2571          call   0x0571                         
1528  0823          movf   0x23,W                        
1529  3807          iorlw  0x07                           
152A  2571          call   0x0571                         
152B  2571          call   0x0571                         
152C  083B          movf   0x3B,W                        
152D  00F8          movwf  0x78                          
152E  205C          call   0x005C                          
152F  0BF8          decfsz 0x78,f                          
1530  2D2E          goto   0x052E                         
1531  3400          retlw 0x00
1532  00B5          movwf  0x35                          
1533  1434          bsf    0x34,0x0                      
1534  2565          call   0x0565                         
1535  0835          movf   0x35,W                        
1536  2571          call   0x0571                         
1537  1034          bcf    0x34,0x0                      
1538  083B          movf   0x3B,W                        
1539  00F8          movwf  0x78                          
153A  205C          call   0x005C                          
153B  2565          call   0x0565                         
153C  2571          call   0x0571                         
153D  0635          xorwf  0x35,W                        
153E  3AFF          xorlw  0xFF                          
153F  1903          btfsc  STATUS,Z                       
1540  3400          retlw 0x00
1541  0BF8          decfsz 0x78,f                          
1542  2D3A          goto   0x053A                         
1543  10F0          bcf    0x70,0x1                      
1544  3400          retlw 0x00
1545  30AC          movlw  0xAC                          
1546  2571          call   0x0571                         
1547  3004          movlw  0x4                           
1548  2571          call   0x0571                         
1549  2571          call   0x0571                         
154A  083A          movf   0x3A,W                        
154B  2060          call   0x0060                          
154C  1871          btfsc  0x71,0x0                      
154D  2D52          goto   0x0552                         
154E  1387          bcf    PORTC,0x7                       
154F  2557          call   0x0557                         
1550  1787          bsf    PORTC,0x7                       
1551  3400          retlw 0x00
1552  1085          bcf    PORTA,0x1                       
1553  30F8          movlw  0xF8                          
1554  2558          call   0x0558                         
1555  1485          bsf    PORTA,0x1                       
1556  3400          retlw 0x00
1557  30FF          movlw  0xFF                          
1558  3E01          addlw  0x01                           
1559  1C03          btfss  STATUS,C                       
155A  2D58          goto   0x0558                         
155B  3400          retlw 0x00
155C  01B4          clrf   0x34                          
155D  2565          call   0x0565                         
155E  2571          call   0x0571                         
155F  00A0          movwf  0x20                          
1560  17B4          bsf    0x34,0x7                      
1561  2565          call   0x0565                         
1562  2571          call   0x0571                         
1563  00A1          movwf  0x21                          
1564  3400          retlw 0x00
1565  0E2B          swapf  0x2B,W                        
1566  39F0          andlw  0xF0                          
1567  3801          iorlw  0x01                           
1568  1BAA          btfsc  0x2A,0x7                      
1569  3808          iorlw  0x08                           
156A  1A2B          btfsc  0x2B,0x4                      
156B  3804          iorlw  0x04                           
156C  1834          btfsc  0x34,0x0                      
156D  3A03          xorlw  0x03                           
156E  2571          call   0x0571                         
156F  0D34          rlf    0x34,W                        
1570  0D2A          rlf    0x2A,W                        
1571  00B2          movwf  0x32                          
1572  3008          movlw  0x08                           
1573  00B3          movwf  0x33                          
1574  1871          btfsc  0x71,0x0                      
1575  2D85          goto   0x0585                         
1576  2557          call   0x0557                         
1577  1005          bcf    PORTA,0x0                       
1578  1BB2          btfsc  0x32,0x7                      
1579  1405          bsf    PORTA,0x0                       
157A  1003          bcf    STATUS,C                       
157B  1B88          btfsc  PORTD,0x7                       
157C  1403          bsf    STATUS,C                       
157D  1608          bsf    PORTD,0x4                       
157E  0DB2          rlf    0x32,f                          
157F  2557          call   0x0557                         
1580  1208          bcf    PORTD,0x4                       
1581  0BB3          decfsz 0x33,f                          
1582  2D77          goto   0x0577                         
1583  0932          comf   0x32,W                        
1584  0008          return                               
1585  30FB          movlw  0xFB                          
1586  2558          call   0x0558                         
1587  1286          bcf    PORTB,0x5                       
1588  1BB2          btfsc  0x32,0x7                      
1589  1686          bsf    PORTB,0x5                       
158A  30FD          movlw  0xFD                          
158B  2558          call   0x0558                         
158C  1003          bcf    STATUS,C                       
158D  1907          btfsc  PORTC,0x2                       
158E  1403          bsf    STATUS,C                       
158F  1606          bsf    PORTB,0x4                       
1590  0DB2          rlf    0x32,f                          
1591  30FB          movlw  0xFB                          
1592  2558          call   0x0558                         
1593  1206          bcf    PORTB,0x4                       
1594  0BB3          decfsz 0x33,f                          
1595  2D87          goto   0x0587                         
1596  0932          comf   0x32,W                        
1597  0008          return                               
1598  1471          bsf    0x71,0x0                      
1599  3004          movlw  0x04                           
159A  0087          movwf  PORTC
159B  3001          movlw  0x01                           
159C  00AD          movwf  0x2D                          
159D  01AE          clrf   0x2E                          
159E  2064          call   0x0064                          
159F  3015          movlw  0x15                          
15A0  2060          call   0x0060                          
15A1  1688          bsf    PORTD,0x5                       
15A2  1485          bsf    PORTA,0x1                       
15A3  302F          movlw  0x2F                          
15A4  009D          movwf  0x1D                          
15A5  30C9          movlw  0xC9                          
15A6  2060          call   0x0060                          
15A7  2552          call   0x0552                         
15A8  2D0F          goto   0x050F                         
15A9  1403          bsf    STATUS,C                       
15AA  0D2A          rlf    0x2A,W                        
15AB  0087          movwf  PORTC
15AC  0D2B          rlf    0x2B,W                        
15AD  0088          movwf  PORTD
15AE  3400          retlw 0x00
15AF  30FF          movlw  0xFF                          
15B0  0066          tris   PORTB
15B1  1C3C          btfss  0x3C,0x0                      
15B2  2DB6          goto   0x05B6                         
15B3  1683          bsf    STATUS,RP0                       
15B4  1708          bsf    PORTD,0x6                       
15B5  1283          bcf    STATUS,RP0                       
15B6  172D          bsf    0x2D,0x6                      
15B7  01AE          clrf   0x2E                          
15B8  2064          call   0x0064                          
15B9  3014          movlw  0x14                          
15BA  2060          call   0x0060                          
15BB  142D          bsf    0x2D,0x0                      
15BC  2064          call   0x0064                          
15BD  3005          movlw  0x05                           
15BE  0089          movwf  PORTE
15BF  300E          movlw  0x0E                           
15C0  0085          movwf  PORTA
15C1  300F          movlw  0x0F                           
15C2  0062          option                               
15C3  3064          movlw  0x64                          
15C4  2060          call   0x0060                          
15C5  17AE          bsf    0x2E,0x7                      
15C6  2064          call   0x0064                          
15C7  3014          movlw  0x14                          
15C8  2860          goto   0x0060                          
15C9  300C          movlw  0x0C                           
15CA  08AC          movf   0x2C                          
15CB  1D03          btfss  STATUS,Z                       
15CC  3000          movlw  0x00                           
15CD  0085          movwf  PORTA
15CE  25A9          call   0x05A9                         
15CF  1A3C          btfsc  0x3C,0x4                      
15D0  1388          bcf    PORTD,0x7                       
15D1  18AC          btfsc  0x2C,0x1                      
15D2  2DE3          goto   0x05E3                         
15D3  25F2          call   0x05F2                         
15D4  0906          comf   PORTB,W                         
15D5  00A1          movwf  0x21                          
15D6  1007          bcf    PORTC,0x0                       
15D7  25F2          call   0x05F2                         
15D8  0906          comf   PORTB,W                         
15D9  00A0          movwf  0x20                          
15DA  1D2C          btfss  0x2C,0x2                      
15DB  3400          retlw 0x00
15DC  307F          movlw  0x7F                          
15DD  1B3C          btfsc  0x3C,0x6                      
15DE  2DE1          goto   0x05E1                         
15DF  3017          movlw  0x17                          
15E0  18BC          btfsc  0x3C,0x1                      
15E1  07AA          addwf  0x2A                          
15E2  3400          retlw 0x00
15E3  1DBC          btfss  0x3C,0x3                      
15E4  2DD3          goto   0x05D3                         
15E5  3003          movlw  0x03                           
15E6  0085          movwf  PORTA
15E7  25F2          call   0x05F2                         
15E8  0E06          swapf  PORTB,W                         
15E9  00A0          movwf  0x20                          
15EA  1003          bcf    STATUS,C                       
15EB  0DA0          rlf    0x20                          
15EC  1585          bsf    PORTA,0x3                       
15ED  25F2          call   0x05F2                         
15EE  1806          btfsc  PORTB,0x0                       
15EF  1420          bsf    0x20,0x0                      
15F0  09A0          comf   0x20,f                          
15F1  3400          retlw 0x00
15F2  0000          nop                                  
15F3  2DF4          goto   0x05F4                         
15F4  2DF5          goto   0x05F5                         
15F5  2DF6          goto   0x05F6                         
15F6  2DF7          goto   0x05F7                         
15F7  3400          retlw 0x00
15F8  1370          bcf    0x70,0x6                      
15F9  083B          movf   0x3B,W                        
15FA  00F8          movwf  0x78                          
15FB  3000          movlw  0x00                           
15FC  0066          tris   PORTB
15FD  25F2          call   0x05F2                         
15FE  1009          bcf    PORTE,0x0                       
15FF  193C          btfsc  0x3C,0x2                      
1600  205C          call   0x005C                          
1601  1409          bsf    PORTE,0x0                       
1602  1D3C          btfss  0x3C,0x2                      
1603  2E07          goto   0x0607                         
1604  0BF8          decfsz 0x78,f                          
1605  2DFB          goto   0x05FB                         
1606  3400          retlw 0x00
1607  205C          call   0x005C                          
1608  1C3C          btfss  0x3C,0x0                      
1609  2E0D          goto   0x060D                         
160A  1B08          btfsc  PORTD,0x6                       
160B  2E12          goto   0x0612                         
160C  1770          bsf    0x70,0x6                      
160D  0BF8          decfsz 0x78,f                          
160E  2E07          goto   0x0607                         
160F  183C          btfsc  0x3C,0x0                      
1610  10F0          bcf    0x70,0x1                      
1611  3400          retlw 0x00
1612  1B70          btfsc  0x70,0x6                      
1613  3400          retlw 0x00
1614  1770          bsf    0x70,0x6                      
1615  300A          movlw  0x0A                           
1616  2060          call   0x0060                          
1617  2DF9          goto   L0x05F9
1618  14F0          bsf    0x70,0x1                      
1619  300E          movlw  0x0E                           
161A  182C          btfsc  0x2C,0x0                      
161B  300A          movlw  0x0A                           
161C  0085          movwf  PORTA
161D  25A9          call   0x05A9                         
161E  1A3C          btfsc  0x3C,0x4                      
161F  1788          bsf    PORTD,0x7                       
1620  18AC          btfsc  0x2C,0x1                      
1621  2E2C          goto   0x062C                         
1622  1033          bcf    0x33,0x0                      
1623  0824          movf   0x24,W                        
1624  0086          movwf  PORTB
1625  25F8          call   0x05F8                         
1626  1833          btfsc  0x33,0x0                      
1627  3400          retlw 0x00
1628  1007          bcf    PORTC,0x0                       
1629  1433          bsf    0x33,0x0                      
162A  0823          movf   0x23,W                        
162B  2E24          goto   0x0624                         
162C  0823          movf   0x23,W                        
162D  0086          movwf  PORTB
162E  19BC          btfsc  0x3C,0x3                      
162F  2E43          goto   0x0643                         
1630  1EBC          btfss  0x3C,0x5                      
1631  2E37          goto   0x0637                         
1632  3002          movlw  0x02                           
1633  0085          movwf  PORTA
1634  25F8          call   0x05F8                         
1635  300E          movlw  0x0E                           
1636  0085          movwf  PORTA
1637  1405          bsf    PORTA,0x0                       
1638  1FA3          btfss  0x23,0x7                      
1639  25F8          call   0x05F8                         
163A  1185          bcf    PORTA,0x3                       
163B  1105          bcf    PORTA,0x2                       
163C  1F23          btfss  0x23,0x6                      
163D  25F8          call   0x05F8                         
163E  1505          bsf    PORTA,0x2                       
163F  1085          bcf    PORTA,0x1                       
1640  1EA3          btfss  0x23,0x5                      
1641  25F8          call   0x05F8                         
1642  3400          retlw 0x00
1643  1105          bcf    PORTA,0x2                       
1644  25F8          call   0x05F8                         
1645  3005          movlw  0x05                           
1646  0085          movwf PORTA
1647  25F2          call   0x05F2                         
1648  1009          bcf    PORTE,0x0                       
1649  300B          movlw  0x0B                           
164A  2060          call   0x0060                          
164B  1409          bsf    PORTE,0x0                       
164C  3400          retlw 0x00
164D  3001          movlw  0x1                           
164E  0085          movwf PORTA
164F  25F2          call   0x05F2                         
1650  1009          bcf    PORTE,0x0                       
1651  083A          movf   0x3A,W                        
1652  1FBB          btfss  0x3B,0x7                      
1653  2060          call   0x0060                          
1654  1BBB          btfsc  0x3B,0x7                      
1655  205C          call   0x005C                          
1656  1409          bsf    PORTE,0x0                       
1657  30FA          movlw  0xFA                          
1658  1B3B          btfsc  0x3B,0x6                      
1659  2060          call   0x0060                          
165A  3400          retlw 0x00
165B  01AD          clrf   0x2D                          
165C  3001          movlw  0x01                           
165D  00AE          movwf  0x2E                          
165E  30FF          movlw  0xFF                          
165F  0066          tris   PORTB
1660  300F          movlw  0xF                           
1661  0062          option                               
1662  2064          call   0x0064                          
1663  3014          movlw  0x14                          
1664  2060          call   0x0060                          
1665  300C          movlw  0x0C                           
1666  0085          movwf PORTA
1667  1509          bsf    PORTE,0x2                       
1668  1409          bsf    PORTE,0x0                       
1669  3000          movlw  0x0                           
166A  0066          tris   PORTB
166B  3014          movlw  0x14                          
166C  2860          goto   0x0060                          
166D  1109          bcf    PORTE,0x2                       
166E  0086          movwf  PORTB
166F  1708          bsf    PORTD,0x6                       
1670  1105          bcf    PORTA,0x2                       
1671  1505          bsf    PORTA,0x2                       
1672  1308          bcf    PORTD,0x6                       
1673  3400          retlw 0x00
1674  1485          bsf    PORTA,0x1                       
1675  1003          bcf    STATUS,C                       
1676  0D2A          rlf    0x2A,W                        
1677  0086          movwf  PORTB
1678  1105          bcf    PORTA,0x2                       
1679  1505          bsf    PORTA,0x2                       
167A  1485          bsf    PORTA,0x1                       
167B  0D2B          rlf    0x2B,W                        
167C  0086          movwf  PORTB
167D  1105          bcf    PORTA,0x2                       
167E  1505          bsf    PORTA,0x2                       
167F  0D2C          rlf    0x2C,W                        
1680  0086          movwf  PORTB
1681  1105          bcf    PORTA,0x2                       
1682  1505          bsf    PORTA,0x2                       
1683  1085          bcf    PORTA,0x1                       
1684  3400          retlw 0x00
1685  193D          btfsc  0x3D,0x2                      
1686  2EAF          goto   0x06AF                         
1687  082A          movf   0x2A,W                        
1688  0543          andwf  0x43,W                        
1689  1D03          btfss  STATUS,Z                       
168A  2E97          goto   0x0697                         
168B  1509          bsf    PORTE,0x2                       
168C  3000          movlw  0x0                           
168D  183D          btfsc  0x3D,0x0                      
168E  3001          movlw  0x1                           
168F  18BD          btfsc  0x3D,0x1                      
1690  3050          movlw  0x50                          
1691  266D          call   0x066D                         
1692  2674          call   0x0674                         
1693  30FD          movlw  0xFD                          
1694  3E01          addlw  0x01                           
1695  1C03          btfss  STATUS,C                       
1696  2E94          goto   0x0694                         
1697  30FF          movlw  0xFF                          
1698  0066          tris   PORTB
1699  0000          nop                                  
169A  1009          bcf    PORTE,0x0                       
169B  0000          nop                                  
169C  0906          comf   PORTB,W                         
169D  1409          bsf    PORTE,0x0                       
169E  00A0          movwf  0x20                          
169F  1009          bcf    PORTE,0x0                       
16A0  0000          nop                                  
16A1  0906          comf   PORTB,W                         
16A2  1409          bsf    PORTE,0x0                       
16A3  00A1          movwf  0x21                          
16A4  3000          movlw  0x0                           
16A5  0066          tris   PORTB
16A6  1CBD          btfss  0x3D,0x1                      
16A7  3400          retlw 0x00
16A8  092A          comf   0x2A,W                        
16A9  0543          andwf  0x43,W                        
16AA  1D03          btfss  STATUS,Z                       
16AB  3400          retlw 0x00
16AC  307F          movlw  0x7F                          
16AD  04AA          iorwf  0x2A,f                          
16AE  3400          retlw 0x00
16AF  1509          bsf    PORTE,0x2                       
16B0  3090          movlw  0x90                          
16B1  266D          call   0x066D                         
16B2  1485          bsf    PORTA,0x1                       
16B3  082A          movf   0x2A,W                        
16B4  0086          movwf  PORTB
16B5  1105          bcf    PORTA,0x2                       
16B6  1505          bsf    PORTA,0x2                       
16B7  1085          bcf    PORTA,0x1                       
16B8  2E93          goto   0x0693                         
16B9  3070          movlw  0x70                          
16BA  266D          call   0x066D                         
16BB  30FF          movlw  0xFF                          
16BC  0066          tris   PORTB
16BD  1009          bcf    PORTE,0x0                       
16BE  0000          nop                                  
16BF  0C06          rrf    PORTB,W                         
16C0  1409          bsf    PORTE,0x0                       
16C1  3920          andlw  0x20                          
16C2  3000          movlw  0x00                           
16C3  0066          tris   PORTB
16C4  3400          retlw 0x00
16C5  1509          bsf    PORTE,0x2                       
16C6  1405          bsf    PORTA,0x0                       
16C7  3060          movlw  0x60                          
16C8  266D          call   0x066D                         
16C9  267A          call   0x067A                         
16CA  30D0          movlw  0xD0                          
16CB  266D          call   0x066D                         
16CC  083C          movf   0x3C,W                        
16CD  00F8          movwf  0x78                          
16CE  3001          movlw  0x01                           
16CF  2060          call   0x0060                          
16D0  26B9          call   0x06B9                         
16D1  1D03          btfss  STATUS,Z                       
16D2  2ED5          goto   0x06D5                         
16D3  0BF8          decfsz 0x78,f                          
16D4  2ECE          goto   0x06CE                         
16D5  1005          bcf    PORTA,0x0                       
16D6  30FF          movlw  0xFF                          
16D7  00AA          movwf  0x2A                          
16D8  3007          movlw  0x07                           
16D9  04AB          iorwf  0x2B,f                          
16DA  3400          retlw 0x00
16DB  14F0          bsf    0x70,0x1                      
16DC  082A          movf   0x2A,W                        
16DD  0543          andwf  0x43,W                        
16DE  1D03          btfss  STATUS,Z                       
16DF  2EEB          goto   0x06EB                         
16E0  1509          bsf    PORTE,0x2                       
16E1  1405          bsf    PORTA,0x0                       
16E2  3000          movlw  0x00                           
16E3  183D          btfsc  0x3D,0x0                      
16E4  3001          movlw  0x01                           
16E5  18BD          btfsc  0x3D,0x1                      
16E6  3050          movlw  0x50                          
16E7  266D          call   0x066D                         
16E8  3080          movlw  0x80                          
16E9  266D          call   0x066D                         
16EA  2674          call   0x0674                         
16EB  0823          movf   0x23,W                        
16EC  0086          movwf  PORTB
16ED  1105          bcf    PORTA,0x2                       
16EE  1505          bsf    PORTA,0x2                       
16EF  0824          movf   0x24,W                        
16F0  0086          movwf  PORTB
16F1  1105          bcf    PORTA,0x2                       
16F2  1505          bsf    PORTA,0x2                       
16F3  092A          comf   0x2A,W                        
16F4  0543          andwf  0x43,W                        
16F5  1D03          btfss  STATUS,Z                       
16F6  3400          retlw 0x00
16F7  3010          movlw  0x10                          
16F8  266D          call   0x066D                         
16F9  083B          movf   0x3B,W                        
16FA  00F8          movwf  0x78                          
16FB  205C          call   0x005C                          
16FC  26B9          call   0x06B9                         
16FD  1D03          btfss  STATUS,Z                       
16FE  2F02          goto   0x0702                         
16FF  0BF8          decfsz 0x78,f                          
1700  2EFB          goto   0x06FB                         
1701  10F0          bcf    0x70,0x1                      
1702  1803          btfsc  STATUS,C                       
1703  10F0          bcf    0x70,0x1                      
1704  1005          bcf    PORTA,0x0                       
1705  1CBD          btfss  0x3D,0x1                      
1706  3400          retlw 0x00
1707  307F          movlw  0x7F                          
1708  04AA          iorwf  0x2A,f                          
1709  3400          retlw 0x00
170A  18AC          btfsc  0x2C,0x1                      
170B  2F51          goto   0x0751                         
170C  1032          bcf    0x32,0x0                      
170D  1B86          btfsc  PORTB,0x7                       
170E  1432          bsf    0x32,0x0                      
170F  1683          bsf    STATUS,RP0                       
1710  3037          movlw  0x37                          
1711  0086          movwf  PORTB
1712  1509          bsf    PORTE,0x2                       
1713  1283          bcf    STATUS,RP0                       
1714  3087          movlw  0x87                          
1715  0086          movwf  PORTB
1716  3014          movlw  0x14                          
1717  2060          call   0x0060                          
1718  1C32          btfss  0x32,0x0                      
1719  2F27          goto   0x0727                         
171A  1B70          btfsc  0x70,0x6                      
171B  2F37          goto   0x0737                         
171C  3086          movlw  0x86                          
171D  0086          movwf  PORTB
171E  3032          movlw  0x32                          
171F  0066          tris   PORTB
1720  1106          bcf    PORTB,0x2                       
1721  275F          call   0x075F                         
1722  3033          movlw  0x33                          
1723  0066          tris   PORTB
1724  1506          bsf    PORTB,0x2                       
1725  2755          call   0x0755                         
1726  2F37          goto   0x0737                         
1727  15AD          bsf    0x2D,0x3                      
1728  01AE          clrf   0x2E                          
1729  2064          call   0x0064                          
172A  3014          movlw  0x14                          
172B  2060          call   0x0060                          
172C  17AE          bsf    0x2E,0x7                      
172D  2064          call   0x0064                          
172E  083C          movf   0x3C,W                        
172F  00F8          movwf  0x78                          
1730  0064          clrwdt                               
1731  3032          movlw  0x32                          
1732  2060          call   0x0060                          
1733  1C86          btfss  PORTB,0x1                       
1734  2F37          goto   0x0737                         
1735  0BF8          decfsz 0x78,f                          
1736  2F30          goto   0x0730                         
1737  1370          bcf    0x70,0x6                      
1738  19F6          btfsc  0x76,0x3                      
1739  3400          retlw 0x00
173A  1D76          btfss  0x76,0x2                      
173B  2F3E          goto   0x073E                         
173C  182C          btfsc  0x2C,0x0                      
173D  1770          bsf    0x70,0x6                      
173E  3087          movlw  0x87                          
173F  0086          movwf  PORTB
1740  3032          movlw  0x32                          
1741  0066          tris   PORTB
1742  182C          btfsc  0x2C,0x0                      
1743  1006          bcf    PORTB,0x0                       
1744  1106          bcf    PORTB,0x2                       
1745  275F          call   0x075F                         
1746  1506          bsf    PORTB,0x2                       
1747  1406          bsf    PORTB,0x0                       
1748  2755          call   0x0755                         
1749  1CF6          btfss  0x76,0x1                      
174A  1006          bcf    PORTB,0x0                       
174B  1106          bcf    PORTB,0x2                       
174C  275F          call   0x075F                         
174D  3033          movlw  0x33                          
174E  0066          tris   PORTB
174F  1506          bsf    PORTB,0x2                       
1750  2F55          goto   0x0755                         
1751  1370          bcf    0x70,0x6                      
1752  1976          btfsc  0x76,0x2                      
1753  1770          bsf    0x70,0x6                      
1754  3400          retlw 0x00
1755  01F8          clrf   0x78                          
1756  30E7          movlw  0xE7                          
1757  3E01          addlw  0x01                           
1758  1C03          btfss  STATUS,C                       
1759  2F57          goto   0x0757                         
175A  1C86          btfss  PORTB,0x1                       
175B  3400          retlw 0x00
175C  0BF8          decfsz 0x78,f                          
175D  2F56          goto   0x0756                         
175E  3400          retlw 0x00
175F  01F8          clrf   0x78                          
1760  30E7          movlw  0xE7                          
1761  3E01          addlw  0x01                           
1762  1C03          btfss  STATUS,C                       
1763  2F61          goto   0x0761                         
1764  1886          btfsc  PORTB,0x1                       
1765  3400          retlw 0x00
1766  0BF8          decfsz 0x78,f                          
1767  2F60          goto   0x0760                         
1768  3400          retlw 0x00
1769  0841          movf   0x41,W                        
176A  00A0          movwf  0x20                          
176B  0842          movf   0x42,W                        
176C  00A1          movwf  0x21                          
176D  3010          movlw  0x10                          
176E  00B2          movwf  0x32                          
176F  2755          call   0x0755                         
1770  1003          bcf    STATUS,C                       
1771  1C06          btfss  PORTB,0x0                       
1772  1403          bsf    STATUS,C                       
1773  0CA1          rrf    0x21,f                          
1774  0CA0          rrf    0x20,f                          
1775  1106          bcf    PORTB,0x2                       
1776  275F          call   0x075F                         
1777  1506          bsf    PORTB,0x2                       
1778  03B2          decf   0x32,f                          
1779  1903          btfsc  STATUS,Z                       
177A  3400          retlw 0x00
177B  1820          btfsc  0x20,0x0                      
177C  2F6F          goto   0x076F                         
177D  1003          bcf    STATUS,C                       
177E  0CA1          rrf    0x21,f                          
177F  0CA0          rrf    0x20,f                          
1780  0BB2          decfsz 0x32,f                          
1781  2F7D          goto   0x077D                         
1782  1C3D          btfss  0x3D,0x0                      
1783  3400          retlw 0x00
1784  1CAC          btfss  0x2C,0x1                      
1785  3400          retlw 0x00
1786  0C20          rrf    0x20,W                        
1787  0620          xorwf  0x20,W                        
1788  3902          andlw  0x02                           
1789  3006          movlw  PORTB
178A  1D03          btfss  STATUS,Z                       
178B  06A0          xorwf  0x20                          
178C  3400          retlw 0x00
178D  14F0          bsf    0x70,0x1                      
178E  1106          bcf    PORTB,0x2                       
178F  275F          call   0x075F                         
1790  3083          movlw  0x83                          
1791  0086          movwf  PORTB
1792  3030          movlw  0x30                          
1793  0066          tris   PORTB
1794  0841          movf   0x41,W                        
1795  00B2          movwf  0x32                          
1796  0842          movf   0x42,W                        
1797  00B3          movwf  0x33                          
1798  3010          movlw  0x10                          
1799  00B4          movwf  0x34                          
179A  1BB3          btfsc  0x33,0x7                      
179B  2FA3          goto   0x07A3                         
179C  03B4          decf   0x34,f                          
179D  0DA3          rlf    0x23,f                          
179E  0DA4          rlf    0x24,f                          
179F  0DB2          rlf    0x32,f                          
17A0  0DB3          rlf    0x33,f                          
17A1  1FB3          btfss  0x33,0x7                      
17A2  2F9C          goto   0x079C                         
17A3  0DA3          rlf    0x23,f                          
17A4  0DA4          rlf    0x24,f                          
17A5  1006          bcf    PORTB,0x0                       
17A6  1803          btfsc  STATUS,C                       
17A7  1406          bsf    PORTB,0x0                       
17A8  1086          bcf    PORTB,0x1                       
17A9  1486          bsf    PORTB,0x1                       
17AA  18AC          btfsc  0x2C,0x1                      
17AB  1086          bcf    PORTB,0x1                       
17AC  1486          bsf    PORTB,0x1                       
17AD  18AC          btfsc  0x2C,0x1                      
17AE  1086          bcf    PORTB,0x1                       
17AF  1486          bsf    PORTB,0x1                       
17B0  0BB4          decfsz 0x34,f                          
17B1  2FA3          goto   0x07A3                         
17B2  3033          movlw  0x33                          
17B3  0066          tris   PORTB
17B4  1506          bsf    PORTB,0x2                       
17B5  083B          movf   0x3B,W                        
17B6  00F8          movwf  0x78                          
17B7  205C          call   0x005C                          
17B8  1C86          btfss  PORTB,0x1                       
17B9  3400          retlw 0x00
17BA  0BF8          decfsz 0x78,f                          
17BB  2FB7          goto   0x07B7                         
17BC  10F0          bcf    0x70,0x1                      
17BD  3400          retlw 0x00
17BE  1CF6          btfss  0x76,0x1                      
17BF  3400          retlw 0x00
17C0  0185          clrf   PORTA
17C1  3001          movlw  0x01                           
17C2  00AD          movwf  0x2D                          
17C3  01AE          clrf   0x2E                          
17C4  2064          call   0x0064                          
17C5  3014          movlw  0x14                          
17C6  2060          call   0x0060                          
17C7  1688          bsf    PORTD,0x5                       
17C8  302F          movlw  0x2F                          
17C9  009D          movwf  0x1D                          
17CA  3064          movlw  0x64                          
17CB  2060          call   0x0060                          
17CC  1485          bsf    PORTA,0x1                       
17CD  3020          movlw  0x20                          
17CE  2060          call   0x0060                          
17CF  1606          bsf    PORTB,0x4                       
17D0  3040          movlw  0x40                          
17D1  2060          call   0x0060                          
17D2  1206          bcf    PORTB,0x4                       
17D3  3001          movlw  0x1                           
17D4  2860          goto   0x0060                          
17D5  14F0          bsf    0x70,0x1                      
17D6  0823          movf   0x23,W                        
17D7  00B2          movwf  0x32                          
17D8  0824          movf   0x24,W                        
17D9  00B3          movwf  0x33                          
17DA  3010          movlw  0x10                          
17DB  00B4          movwf  0x34                          
17DC  1286          bcf    PORTB,0x5                       
17DD  1832          btfsc  0x32,0x0                      
17DE  1686          bsf    PORTB,0x5                       
17DF  1606          bsf    PORTB,0x4                       
17E0  27D3          call   0x07D3                         
17E1  1206          bcf    PORTB,0x4                       
17E2  27D3          call   0x07D3                         
17E3  0CB3          rrf    0x33,f                          
17E4  0CB2          rrf    0x32,f                          
17E5  0BB4          decfsz 0x34,f                          
17E6  2FDC          goto   0x07DC                         
17E7  1286          bcf    PORTB,0x5                       
17E8  3400          retlw 0x00
17E9  3020          movlw  0x20                          
17EA  0066          tris   PORTB
17EB  01A0          clrf   0x20                          
17EC  01A1          clrf   0x21                          
17ED  1606          bsf    PORTB,0x4                       
17EE  3064          movlw  0x64                          
17EF  00F8          movwf  0x78                          
17F0  27D3          call   0x07D3                         
17F1  1A86          btfsc  PORTB,0x5                       
17F2  2FF7          goto   0x07F7                         
17F3  0BF8          decfsz 0x78,f                          
17F4  2FF0          goto   0x07F0                         
17F5  09A0          comf   0x20,f                          
17F6  09A1          comf   0x21,f                          
17F7  27D3          call   0x07D3                         
17F8  1206          bcf    PORTB,0x4                       
17F9  27D3          call   0x07D3                         
17FA  3000          movlw  0x00                           
17FB  0066          tris   PORTB
17FC  3400          retlw 0x00
17FD  3FFF          addlw  0xff                          
17FE  3FFF          addlw  0xff                          
17FF  3FFF          addlw  0xff                          
1800  286E          goto   0x006E                          
1801  28ED          goto   0x00ED                          
1802  29E5          goto   0x01E5                         
1803  29BA          goto   0x01BA                         
1804  29DE          goto   0x01DE                         
1805  287E          goto   0x007E                          
1806  28ED          goto   0x00ED                          
1807  29E5          goto   0x01E5                         
1808  29BA          goto   0x01BA                         
1809  29DE          goto   0x01DE                         
180A  2890          goto   0x0090                          
180B  28ED          goto   0x00ED                          
180C  29E5          goto   0x01E5                         
180D  29BA          goto   0x01BA                         
180E  29DE          goto   0x01DE                         
180F  2A0A          goto   0x020A                         
1810  3400          retlw 0x00
1811  2A6B          goto   0x026B                         
1812  2A7B          goto   0x027B                         
1813  3400          retlw 0x00
1814  29F4          goto   0x01F4                         
1815  3400          retlw 0x00
1816  2A6B          goto   0x026B                         
1817  2A7B          goto   0x027B                         
1818  3400          retlw 0x00
1819  2A95          goto   0x0295                         
181A  3400          retlw 0x00
181B  2AAA          goto   0x02AA                         
181C  2ABE          goto   0x02BE                         
181D  3400          retlw 0x00
181E  2AFC          goto   0x02FC                         
181F  3400          retlw 0x00
1820  2B03          goto   0x0303                         
1821  2B2B          goto   0x032B                         
1822  3400          retlw 0x00
1823  2BB6          goto   0x03B6                         
1824  3400          retlw 0x00
1825  2BC7          goto   0x03C7                         
1826  2BD6          goto   0x03D6                         
1827  3400          retlw 0x00
1828  2C39          goto   0x0439                         
1829  3400          retlw 0x00
182A  2C52          goto   0x0452                         
182B  2C6C          goto   0x46C                         
182C  2C49          goto   0x0449                         
182D  2CB7          goto   0x04B7                         
182E  2D15          goto   0x0515                         
182F  2D17          goto   0x0517                         
1830  2D20          goto   0x0520                         
1831  3400          retlw 0x00
1832  2CC8          goto   0x04C8                         
1833  2D15          goto   0x0515                         
1834  2D17          goto   0x0517                         
1835  2D20          goto   0x0520                         
1836  3400          retlw 0x00
1837  2CBD          goto   0x04BD                         
1838  2D15          goto   0x0515                         
1839  2D17          goto   0x0517                         
183A  2D20          goto   0x0520                         
183B  3400          retlw 0x00
183C  2E7E          goto   0x067E                         
183D  3400          retlw 0x00
183E  2E8A          goto   0x068A                         
183F  2EBA          goto   0x06BA                         
1840  3400          retlw 0x00
1841  01A1          clrf   0x21                          
1842  083E          movf   0x3E,W                        
1843  3ED9          addlw  0xD9                          
1844  0782          addwf  PCL,f
1845  2D4A          goto   0x054A                         
1846  2D82          goto   0x0582                         
1847  2D4A          goto   0x054A                         
1848  00A6          movwf  0x26                          
1849  083E          movf   0x3E,W                        
184A  3ED9          addlw  0xD9                          
184B  0782          addwf  PCL,f
184C  2DBA          goto   0x05BA                         
184D  2DCF          goto   0x05CF                         
184E  2DBA          goto   0x05BA                         
184F  083E          movf   0x3E,W                        
1850  3ED9          addlw  0xD9                          
1851  0782          addwf  PCL,f
1852  2DE8          goto   0x05E8                         
1853  2E2B          goto   0x062B                         
1854  2DE8          goto   0x05E8                         
1855  0841          movf   0x41,W                        
1856  06A0          xorwf  0x20                          
1857  0842          movf   0x42,W                        
1858  06A1          xorwf  0x21                          
1859  3400          retlw 0x00
185A  018A          clrf   PCLATH
185B  233B          call   0x033B                         
185C  158A          bsf    PCLATH,0x3                       
185D  160A          bsf    PCLATH,0x4                       
185E  3400          retlw 0x00
185F  018A          clrf   PCLATH                           
1860  2330          call   0x0330                         
1861  158A          bsf    PCLATH,0x3                       
1862  160A          bsf    PCLATH,0x4                       
1863  3400          retlw 0x00
1864  018A          clrf   PCLATH                           
1865  2176          call   0x0176                         
1866  158A          bsf    PCLATH,0x3                       
1867  160A          bsf    PCLATH,0x4                       
1868  3400          retlw 0x00
1869  018A          clrf   PCLATH                           
186A  20F8          call   0x00F8                          
186B  158A          bsf    PCLATH,0x3                       
186C  160A          bsf    PCLATH,0x4                       
186D  3400          retlw 0x00
186E  3001          movlw  0x01                           
186F  00F9          movwf  0x79                          
1870  1683          bsf    STATUS,RP0                       
1871  307F          movlw  0x7F                          
1872  0086          movwf  PORTB
1873  1505          bsf    PORTA,0x2                       
1874  1409          bsf    PORTE,0x0                       
1875  3018          movlw  0x18                          
1876  0087          movwf  PORTC
1877  1588          bsf    PORTD,0x3                       
1878  1283          bcf    STATUS,RP0                       
1879  1108          bcf    PORTD,0x2                       
187A  1109          bcf    PORTE,0x2                       
187B  3089          movlw  0x89                          
187C  0084          movwf FSR
187D  28B4          goto   0x00B4                          
187E  3002          movlw  0x02                           
187F  00F9          movwf  0x79                          
1880  1683          bsf    STATUS,RP0                       
1881  30FF          movlw  0xFF                          
1882  0086          movwf  PORTB
1883  1505          bsf    PORTA,0x2                       
1884  3005          movlw  0x05                           
1885  0089          movwf  PORTE
1886  307F          movlw  0x7F                          
1887  0087          movwf  PORTC
1888  300F          movlw  0x0F                           
1889  0488          iorwf  PORTD,f
188A  1283          bcf    STATUS,RP0                       
188B  309F          movlw  0x9F                          
188C  0588          andwf  PORTD,f
188D  3088          movlw  0x88                          
188E  0084          movwf FSR
188F  28B4          goto   0x00B4                          
1890  01F9          clrf   0x79                          
1891  1085          bcf    PORTA,0x1                       
1892  1206          bcf    PORTB,0x4                       
1893  3086          movlw  0x86                          
1894  0084          movwf FSR
1895  1E88          btfss  PORTD,0x5                       
1896  289A          goto   0x009A                          
1897  08AC          movf   0x2C                          
1898  1D03          btfss  STATUS,Z                       
1899  3400          retlw 0x00
189A  13AE          bcf    0x2E,0x7                      
189B  2069          call   0x0069                          
189C  3005          movlw  0x05                           
189D  2064          call   0x0064                          
189E  3001          movlw  0x01                           
189F  00AD          movwf  0x2D                          
18A0  01AE          clrf   0x2E                          
18A1  2069          call   0x0069                          
18A2  3005          movlw  0x05                           
18A3  2064          call   0x0064                          
18A4  0180          clrf   INDF
18A5  3001          movlw  0x01                           
18A6  1A88          btfsc  PORTD,0x5                       
18A7  28AA          goto   0x00AA                          
18A8  1688          bsf    PORTD,0x5                       
18A9  30FA          movlw  0xFA                          
18AA  2064          call   0x0064                          
18AB  30EC          movlw  0xEC                          
18AC  1485          bsf    PORTA,0x1                       
18AD  3E01          addlw  0x01                           
18AE  1085          bcf    PORTA,0x1                       
18AF  1C03          btfss  STATUS,C                       
18B0  28AC          goto   0x00AC                          
18B1  01AD          clrf   0x2D                          
18B2  3010          movlw  0x10                          
18B3  28DD          goto   0x00DD                          
18B4  1E08          btfss  PORTD,0x4                       
18B5  28B9          goto   0x00B9                          
18B6  08AC          movf   0x2C                          
18B7  1D03          btfss  STATUS,Z                       
18B8  3400          retlw 0x00
18B9  13AE          bcf    0x2E,0x7                      
18BA  2069          call   0x0069                          
18BB  3005          movlw  0x05                           
18BC  2064          call   0x0064                          
18BD  01AD          clrf   0x2D                          
18BE  01AE          clrf   0x2E                          
18BF  2069          call   0x0069                          
18C0  3005          movlw  0x05                           
18C1  2064          call   0x0064                          
18C2  0180          clrf   INDF
18C3  3001          movlw  0x01                           
18C4  1A08          btfsc  PORTD,0x4                       
18C5  28CB          goto   0x00CB                          
18C6  1608          bsf    PORTD,0x4                       
18C7  1485          bsf    PORTA,0x1                       
18C8  1786          bsf    PORTB,0x7                       
18C9  1487          bsf    PORTC,0x1                       
18CA  30FA          movlw  0xFA                          
18CB  2064          call   0x0064                          
18CC  30EC          movlw  0xEC                          
18CD  1708          bsf    PORTD,0x6                       
18CE  1508          bsf    PORTD,0x2                       
18CF  1308          bcf    PORTD,0x6                       
18D0  1108          bcf    PORTD,0x2                       
18D1  3E01          addlw  0x01                           
18D2  1C03          btfss  STATUS,C                       
18D3  28CD          goto   0x00CD                          
18D4  1879          btfsc  0x79,0x0                      
18D5  28DA          goto   0x00DA                          
18D6  3020          movlw  0x20                          
18D7  00AE          movwf  0x2E                          
18D8  3020          movlw  0x20                          
18D9  28DD          goto   0x00DD                          
18DA  3010          movlw  0x10                          
18DB  00AE          movwf  0x2E                          
18DC  3004          movlw  0x04                           
18DD  0080          movwf  INDF
18DE  2069          call   0x0069                          
18DF  3005          movlw  0x05                           
18E0  2064          call   0x0064                          
18E1  17AE          bsf    0x2E,0x7                      
18E2  2069          call   0x0069                          
18E3  3014          movlw  0x14                          
18E4  2064          call   0x0064                          
18E5  082A          movf   0x2A,W                        
18E6  00B3          movwf  0x33                          
18E7  082B          movf   0x2B,W                        
18E8  00F8          movwf  0x78                          
18E9  042A          iorwf  0x2A,W                        
18EA  1903          btfsc  STATUS,Z                       
18EB  3400          retlw 0x00
18EC  1770          bsf    0x70,0x6                      
18ED  307F          movlw  0x7F                          
18EE  00B6          movwf  0x36                          
18EF  30FF          movlw  0xFF                          
18F0  00B5          movwf  0x35                          
18F1  3012          movlw  0x12                          
18F2  00B4          movwf  0x34                          
18F3  1879          btfsc  0x79,0x0                      
18F4  2938          goto   0x0138                         
18F5  18F9          btfsc  0x79,0x1                      
18F6  2979          goto   0x0179                         
18F7  1206          bcf    PORTB,0x4                       
18F8  1E06          btfss  PORTB,0x4                       
18F9  28FD          goto   0x00FD                          
18FA  0BB4          decfsz 0x34,f                          
18FB  28F8          goto   0x00F8                          
18FC  3400          retlw 0x00
18FD  1A06          btfsc  PORTB,0x4                       
18FE  2907          goto   0x0107                         
18FF  1A06          btfsc  PORTB,0x4                       
1900  2907          goto   0x0107                         
1901  1A06          btfsc  PORTB,0x4                       
1902  2907          goto   0x0107                         
1903  1A06          btfsc  PORTB,0x4                       
1904  2907          goto   0x0107                         
1905  1E06          btfss  PORTB,0x4                       
1906  3400          retlw 0x00
1907  3006          movlw  0x06                           
1908  00B4          movwf  0x34                          
1909  3010          movlw  0x10                          
190A  1E06          btfss  PORTB,0x4                       
190B  28FD          goto   0x00FD                          
190C  0BB4          decfsz 0x34,f                          
190D  290A          goto   0x010A                         
190E  00B4          movwf  0x34                          
190F  0181          clrf   TMR0
1910  1A06          btfsc  PORTB,0x4                       
1911  2910          goto   0x0110                         
1912  1FB6          btfss  0x36,0x7                      
1913  1200          bcf    INDF,0x4                       
1914  0801          movf   TMR0,W                         
1915  07C5          addwf  0x45,f                          
1916  0D36          rlf    0x36,W                        
1917  0DB5          rlf    0x35,f                          
1918  0DB6          rlf    0x36,f                          
1919  1003          bcf    STATUS,C                       
191A  0DA0          rlf    0x20,f                          
191B  0DA1          rlf    0x21,f                          
191C  1A06          btfsc  PORTB,0x4                       
191D  1420          bsf    0x20,0x0                      
191E  03B4          decf   0x34,f                          
191F  1C35          btfss  0x35,0x0                      
1920  2926          goto   0x0126                         
1921  1903          btfsc  STATUS,Z                       
1922  292A          goto   0x012A                         
1923  1E06          btfss  PORTB,0x4                       
1924  2923          goto   0x0123                         
1925  290F          goto   0x010F                         
1926  2927          goto   0x0127                         
1927  1600          bsf    INDF,0x4                       
1928  1D03          btfss  STATUS,Z                       
1929  290F          goto   0x010F                         
192A  1F70          btfss  0x70,0x6                      
192B  3400          retlw 0x00
192C  0064          clrwdt                               
192D  3010          movlw  0x10                          
192E  00B4          movwf  0x34                          
192F  3001          movlw  0x01                           
1930  02B3          subwf  0x33                          
1931  1C03          btfss  STATUS,C                       
1932  03F8          decf   0x78,f                          
1933  0878          movf   0x78,W                        
1934  0433          iorwf  0x33,W                        
1935  1D03          btfss  STATUS,Z                       
1936  290F          goto   0x010F                         
1937  3400          retlw 0x00
1938  1109          bcf    PORTE,0x2                       
1939  1D09          btfss  PORTE,0x2                       
193A  293E          goto   0x013E                         
193B  0BB4          decfsz 0x34,f                          
193C  2939          goto   0x0139                         
193D  3400          retlw 0x00
193E  1909          btfsc  PORTE,0x2                       
193F  2948          goto   0x0148                         
1940  1909          btfsc  PORTE,0x2                       
1941  2948          goto   0x0148                         
1942  1909          btfsc  PORTE,0x2                       
1943  2948          goto   0x0148                         
1944  1909          btfsc  PORTE,0x2                       
1945  2948          goto   0x0148                         
1946  1D09          btfss  PORTE,0x2                       
1947  3400          retlw 0x00
1948  3006          movlw  0x06                           
1949  00B4          movwf  0x34                          
194A  3010          movlw  0x10                          
194B  1D09          btfss  PORTE,0x2                       
194C  293E          goto   0x013E                         
194D  0BB4          decfsz 0x34,f                          
194E  294B          goto   0x014B                         
194F  00B4          movwf  0x34                          
1950  0181          clrf   TMR0
1951  1909          btfsc  PORTE,0x2                       
1952  2951          goto   0x0151                         
1953  1FB6          btfss  0x36,0x7                      
1954  1100          bcf    INDF,0x2                       
1955  0801          movf   TMR0,W                         
1956  07C5          addwf  0x45,f                          
1957  0D36          rlf    0x36,W                        
1958  0DB5          rlf    0x35,f                          
1959  0DB6          rlf    0x36,f                          
195A  1003          bcf    STATUS,C                       
195B  0DA0          rlf    0x20,f                          
195C  0DA1          rlf    0x21,f                          
195D  1909          btfsc  PORTE,0x2                       
195E  1420          bsf    0x20,0x0                      
195F  03B4          decf   0x34,f                          
1960  1C35          btfss  0x35,0x0                      
1961  2967          goto   0x0167                         
1962  1903          btfsc  STATUS,Z                       
1963  296B          goto   0x016B                         
1964  1D09          btfss  PORTE,0x2                       
1965  2964          goto   0x0164                         
1966  2950          goto   0x0150                         
1967  2968          goto   0x0168                         
1968  1500          bsf    INDF,0x2                       
1969  1D03          btfss  STATUS,Z                       
196A  2950          goto   0x0150                         
196B  1F70          btfss  0x70,0x6                      
196C  3400          retlw 0x00
196D  0064          clrwdt                               
196E  3010          movlw  0x10                          
196F  00B4          movwf  0x34                          
1970  3001          movlw  0x01                           
1971  02B3          subwf  0x33,f                          
1972  1C03          btfss  STATUS,C                       
1973  03F8          decf   0x78,f                          
1974  0878          movf   0x78,W                        
1975  0433          iorwf  0x33,W                        
1976  1D03          btfss  STATUS,Z                       
1977  2950          goto   0x0150                         
1978  3400          retlw 0x00
1979  1288          bcf    PORTD,0x5                       
197A  1E88          btfss  PORTD,0x5                       
197B  297F          goto   0x017F                         
197C  0BB4          decfsz 0x34,f                          
197D  297A          goto   0x017A                         
197E  3400          retlw 0x00
197F  1A88          btfsc  PORTD,0x5                       
1980  2989          goto   0x0189                         
1981  1A88          btfsc  PORTD,0x5                       
1982  2989          goto   0x0189                         
1983  1A88          btfsc  PORTD,0x5                       
1984  2989          goto   0x0189                         
1985  1A88          btfsc  PORTD,0x5                       
1986  2989          goto   0x0189                         
1987  1E88          btfss  PORTD,0x5                       
1988  3400          retlw 0x00
1989  3006          movlw  0x06                           
198A  00B4          movwf  0x34                          
198B  3010          movlw  0x10                          
198C  1E88          btfss  PORTD,0x5                       
198D  297F          goto   0x017F                         
198E  0BB4          decfsz 0x34                          
198F  298C          goto   0x018C                         
1990  00B4          movwf  0x34                          
1991  0181          clrf   TMR0
1992  1A88          btfsc  PORTD,0x5                       
1993  2992          goto   0x0192                         
1994  1FB6          btfss  0x36,0x7                      
1995  1280          bcf    INDF,0x5                       
1996  0801          movf   TMR0,W                         
1997  07C5          addwf  0x45,f                          
1998  0D36          rlf    0x36,W                        
1999  0DB5          rlf    0x35,f                          
199A  0DB6          rlf    0x36,f                          
199B  1003          bcf    STATUS,C                       
199C  0DA0          rlf    0x20,f                          
199D  0DA1          rlf    0x21,f                          
199E  1A88          btfsc  PORTD,0x5                       
199F  1420          bsf    0x20,0x0                      
19A0  03B4          decf   0x34                          
19A1  1C35          btfss  0x35,0x0                      
19A2  29A8          goto   0x01A8                         
19A3  1903          btfsc  STATUS,Z                       
19A4  29AC          goto   0x01AC                         
19A5  1E88          btfss  PORTD,0x5                       
19A6  29A5          goto   0x01A5                         
19A7  2991          goto   0x0191                         
19A8  29A9          goto   0x01A9                         
19A9  1680          bsf    INDF,0x5                       
19AA  1D03          btfss  STATUS,Z                       
19AB  2991          goto   0x0191                         
19AC  1F70          btfss  0x70,0x6                      
19AD  3400          retlw 0x00
19AE  0064          clrwdt                               
19AF  3010          movlw  0x10                          
19B0  00B4          movwf  0x34                          
19B1  3001          movlw  0x1                           
19B2  02B3          subwf  0x33                          
19B3  1C03          btfss  STATUS,C                       
19B4  03F8          decf   0x78                          
19B5  0878          movf   0x78,W                        
19B6  0433          iorwf  0x33,W                        
19B7  1D03          btfss  STATUS,Z                       
19B8  2991          goto   0x0191                         
19B9  3400          retlw 0x00
19BA  306F          movlw  0x6F                          
19BB  18AC          btfsc  0x2C,0x1                      
19BC  302F          movlw  0x2F                          
19BD  1370          bcf    0x70,0x6                      
19BE  20EE          call   0x00EE                          
19BF  205A          call   0x005A                          
19C0  1903          btfsc  STATUS,Z                       
19C1  29DC          goto   0x01DC                         
19C2  0823          movf   0x23,W                        
19C3  00B5          movwf  0x35                          
19C4  0824          movf   0x24,W                        
19C5  390F          andlw  0x0F                           
19C6  3840          iorlw  0x40                          
19C7  00B6          movwf  0x36                          
19C8  20F1          call   0x00F1                          
19C9  083B          movf   0x3B,W                        
19CA  00F8          movwf  0x78                          
19CB  083A          movf   0x3A,W                        
19CC  00B3          movwf  0x33                          
19CD  305F          movlw  0x5F                          
19CE  18AC          btfsc  0x2C,0x1                      
19CF  303F          movlw  0x3F                          
19D0  1770          bsf    0x70,0x6                      
19D1  20EE          call   0x00EE                          
19D2  306F          movlw  0x6F                          
19D3  18AC          btfsc  0x2C,0x1                      
19D4  302F          movlw  0x2F                          
19D5  1370          bcf    0x70,0x6                      
19D6  20EE          call   0x00EE                          
19D7  3014          movlw  0x14                          
19D8  183C          btfsc  0x3C,0x0                      
19D9  2064          call   0x0064                          
19DA  205A          call   0x005A                          
19DB  1903          btfsc  STATUS,Z                       
19DC  14F0          bsf    0x70,0x1                      
19DD  3400          retlw 0x00
19DE  083B          movf   0x3B,W                        
19DF  00F8          movwf  0x78                          
19E0  083A          movf   0x3A,W                        
19E1  00B3          movwf  0x33                          
19E2  300F          movlw  0xF                           
19E3  1770          bsf    0x70,0x6                      
19E4  28EE          goto   0x00EE                          
19E5  01C5          clrf   0x45                          
19E6  306F          movlw  0x6F                          
19E7  182C          btfsc  0x2C,0x0                      
19E8  30FF          movlw  0xFF                          
19E9  18AC          btfsc  0x2C,0x1                      
19EA  302F          movlw  0x2F                          
19EB  192C          btfsc  0x2C,0x2                      
19EC  301F          movlw  0x1F                          
19ED  1370          bcf    0x70,0x6                      
19EE  20EE          call   0x00EE                          
19EF  0845          movf   0x45,W                        
19F0  182C          btfsc  0x2C,0x0                      
19F1  00A0          movwf  0x20                          
19F2  205A          call   0x005A                          
19F3  2855          goto   0x0055                          
19F4  1471          bsf    0x71,0x0                      
19F5  1A88          btfsc  PORTD,0x5                       
19F6  2A2B          goto   0x022B                         
19F7  0186          clrf   PORTB
19F8  3030          movlw  0x30                          
19F9  0066          tris   PORTB
19FA  3004          movlw  0x04                           
19FB  0067          tris   PORTC
19FC  3020          movlw  0x20                          
19FD  0088          movwf  PORTD
19FE  3014          movlw  0x14                          
19FF  2064          call   0x0064                          
1A00  17AE          bsf    0x2E,0x7                      
1A01  2069          call   0x0069                          
1A02  300A          movlw  0x0A                           
1A03  2064          call   0x0064                          
1A04  3020          movlw  0x20                          
1A05  0066          tris   PORTB
1A06  3000          movlw  0x00                           
1A07  0067          tris   PORTC
1A08  142D          bsf    0x2D,0x0                      
1A09  2A23          goto   0x0223                         
1A0A  1071          bcf    0x71,0x0                      
1A0B  1B06          btfsc  PORTB,0x6                       
1A0C  2A2B          goto   0x022B                         
1A0D  0186          clrf   PORTB
1A0E  3024          movlw  0x24                          
1A0F  0065          tris   PORTA
1A10  301E          movlw  0x1E                          
1A11  0066          tris   PORTB
1A12  01AD          clrf   0x2D                          
1A13  3008          movlw  0x08                           
1A14  00AE          movwf  0x2E                          
1A15  2069          call   0x0069                          
1A16  300A          movlw  0x0A                           
1A17  2064          call   0x0064                          
1A18  3040          movlw  0x40                          
1A19  0086          movwf  PORTB
1A1A  3014          movlw  0x14                          
1A1B  2064          call   0x0064                          
1A1C  17AE          bsf    0x2E,0x7                      
1A1D  2069          call   0x0069                          
1A1E  300A          movlw  0x0A                           
1A1F  2064          call   0x0064                          
1A20  3014          movlw  0x14                          
1A21  0066          tris   PORTB
1A22  11AE          bcf    0x2E,0x3                      
1A23  13AE          bcf    0x2E,0x7                      
1A24  2069          call   0x0069                          
1A25  300A          movlw  0x0A                           
1A26  2064          call   0x0064                          
1A27  1406          bsf    PORTB,0x0                       
1A28  1485          bsf    PORTA,0x1                       
1A29  300A          movlw  0x0A                           
1A2A  2064          call   0x0064                          
1A2B  1D76          btfss  0x76,0x2                      
1A2C  3400          retlw 0x00
1A2D  01B4          clrf   0x34                          
1A2E  1433          bsf    0x33,0x0                      
1A2F  1406          bsf    PORTB,0x0                       
1A30  1485          bsf    PORTA,0x1                       
1A31  3010          movlw  0x10                          
1A32  1976          btfsc  0x76,0x2                      
1A33  3011          movlw  0x11                          
1A34  182C          btfsc  0x2C,0x0                      
1A35  3A30          xorlw  0x30                          
1A36  224C          call   0x024C                         
1A37  0D2A          rlf    0x2A,W                        
1A38  0D2B          rlf    0x2B,W                        
1A39  224C          call   0x024C                         
1A3A  0C33          rrf    0x33,W                        
1A3B  0D2A          rlf    0x2A,W                        
1A3C  224C          call   0x024C                         
1A3D  0834          movf   0x34,W                        
1A3E  224C          call   0x024C                         
1A3F  1006          bcf    PORTB,0x0                       
1A40  1085          bcf    PORTA,0x1                       
1A41  2A42          goto   0x0242                         
1A42  2A43          goto   0x0243                         
1A43  1586          bsf    PORTB,0x3                       
1A44  1606          bsf    PORTB,0x4                       
1A45  1186          bcf    PORTB,0x3                       
1A46  1206          bcf    PORTB,0x4                       
1A47  1586          bsf    PORTB,0x3                       
1A48  1606          bsf    PORTB,0x4                       
1A49  1186          bcf    PORTB,0x3                       
1A4A  1206          bcf    PORTB,0x4                       
1A4B  3400          retlw 0x00
1A4C  00B2          movwf  0x32                          
1A4D  3008          movlw  0x08                           
1A4E  00B5          movwf  0x35                          
1A4F  1871          btfsc  0x71,0x0                      
1A50  2A5E          goto   0x025E                         
1A51  1086          bcf    PORTB,0x1                       
1A52  1BB2          btfsc  0x32,0x7                      
1A53  1486          bsf    PORTB,0x1                       
1A54  1003          bcf    STATUS,C                       
1A55  1A06          btfsc  PORTB,0x4                       
1A56  1403          bsf    STATUS,C                       
1A57  1586          bsf    PORTB,0x3                       
1A58  0DB2          rlf    0x32,f                          
1A59  1186          bcf    PORTB,0x3                       
1A5A  0BB5          decfsz 0x35,f                          
1A5B  2A51          goto   0x0251                         
1A5C  1086          bcf    PORTB,0x1                       
1A5D  3400          retlw 0x00
1A5E  1107          bcf    PORTC,0x2                       
1A5F  1BB2          btfsc  0x32,0x7                      
1A60  1507          bsf    PORTC,0x2                       
1A61  1003          bcf    STATUS,C                       
1A62  1A86          btfsc  PORTB,0x5                       
1A63  1403          bsf    STATUS,C                       
1A64  1606          bsf    PORTB,0x4                       
1A65  0DB2          rlf    0x32,f                          
1A66  1206          bcf    PORTB,0x4                       
1A67  0BB5          decfsz 0x35,f                          
1A68  2A5E          goto   0x025E                         
1A69  1107          bcf    PORTC,0x2                       
1A6A  3400          retlw 0x00
1A6B  1033          bcf    0x33,0x0                      
1A6C  222F          call   0x022F                         
1A6D  0932          comf   0x32,W                        
1A6E  00A1          movwf  0x21                          
1A6F  0AAA          incf   0x2A                          
1A70  1903          btfsc  STATUS,Z                       
1A71  0AAB          incf   0x2B,f                          
1A72  1433          bsf    0x33,0x0                      
1A73  222F          call   0x022F                         
1A74  0932          comf   0x32,W                        
1A75  00A0          movwf  0x20                          
1A76  03AA          decf   0x2A,f                          
1A77  0A2A          incf   0x2A,W                        
1A78  1903          btfsc  STATUS,Z                       
1A79  03AB          decf   0x2B,f                          
1A7A  3400          retlw 0x00
1A7B  14F0          bsf    0x70,0x1                      
1A7C  1433          bsf    0x33,0x0                      
1A7D  1CBC          btfss  0x3C,0x1                      
1A7E  2A8C          goto   0x028C                         
1A7F  0824          movf   0x24,W                        
1A80  00B4          movwf  0x34                          
1A81  222F          call   0x022F                         
1A82  083B          movf   0x3B,W                        
1A83  00F8          movwf  0x78                          
1A84  205F          call   0x005F                          
1A85  1871          btfsc  0x71,0x0                      
1A86  2A92          goto   0x0292                         
1A87  1A06          btfsc  PORTB,0x4                       
1A88  2A8C          goto   0x028C                         
1A89  0BF8          decfsz 0x78,f                          
1A8A  2A84          goto   0x0284                         
1A8B  10F0          bcf    0x70,0x1                      
1A8C  183C          btfsc  0x3C,0x0                      
1A8D  1C33          btfss  0x33,0x0                      
1A8E  3400          retlw 0x00
1A8F  1033          bcf    0x33,0x0                      
1A90  0823          movf   0x23,W                        
1A91  2A80          goto   0x0280                         
1A92  1A86          btfsc  PORTB,0x5                       
1A93  2A8C          goto   0x028C                         
1A94  2A89          goto   0x0289                         
1A95  1976          btfsc  0x76,0x2                      
1A96  3400          retlw 0x00
1A97  3046          movlw  0x46                          
1A98  183C          btfsc  0x3C,0x0                      
1A99  1C23          btfss  0x23,0x0                      
1A9A  39FD          andlw  0xFD                          
1A9B  00C3          movwf  0x43                          
1A9C  0086          movwf  PORTB
1A9D  3004          movlw  0x04                           
1A9E  2064          call   0x0064                          
1A9F  1606          bsf    PORTB,0x4                       
1AA0  3006          movlw  0x06
1AA1  2064          call   0x0064                          
1AA2  18BC          btfsc  0x3C,0x1                      
1AA3  3400          retlw 0x00
1AA4  1206          bcf    PORTB,0x4                       
1AA5  3001          movlw  0x01                           
1AA6  2064          call   0x0064                          
1AA7  1106          bcf    PORTB,0x2                       
1AA8  3005          movlw  0x05                           
1AA9  2864          goto   0x0064                          
1AAA  3010          movlw  0x10                          
1AAB  00B2          movwf  0x32                          
1AAC  1003          bcf    STATUS,C                       
1AAD  1A06          btfsc  PORTB,0x4                       
1AAE  1403          bsf    STATUS,C                       
1AAF  1506          bsf    PORTB,0x2                       
1AB0  300A          movlw  0x0A                           
1AB1  00B3          movwf  0x33                          
1AB2  0BB3          decfsz 0x33,f                          
1AB3  2AB2          goto   0x02B2                         
1AB4  1106          bcf    PORTB,0x2                       
1AB5  3007          movlw  0x07                           
1AB6  00B3          movwf  0x33                          
1AB7  0BB3          decfsz 0x33,f                          
1AB8  2AB7          goto   0x02B7                         
1AB9  0CA1          rrf    0x21,f                          
1ABA  0CA0          rrf    0x20,f                          
1ABB  0BB2          decfsz 0x32,f                          
1ABC  2AAC          goto   0x02AC                         
1ABD  2855          goto   0x0055                          
1ABE  1206          bcf    PORTB,0x4                       
1ABF  3000          movlw  0x00                           
1AC0  0066          tris   PORTB
1AC1  3010          movlw  0x10                          
1AC2  00B2          movwf  0x32                          
1AC3  0843          movf   0x43,W                        
1AC4  1823          btfsc  0x23,0x0                      
1AC5  3810          iorlw  0x10                          
1AC6  0086          movwf  PORTB
1AC7  300A          movlw  0x0A                           
1AC8  00B3          movwf  0x33                          
1AC9  0BB3          decfsz 0x33,f                          
1ACA  2AC9          goto   0x02C9                         
1ACB  1106          bcf    PORTB,0x2                       
1ACC  3007          movlw  0x07                           
1ACD  00B3          movwf  0x33                          
1ACE  0BB3          decfsz 0x33,f                          
1ACF  2ACE          goto   0x02CE                         
1AD0  0C24          rrf    0x24,W                        
1AD1  0CA3          rrf    0x23,f                          
1AD2  0CA4          rrf    0x24,f                          
1AD3  0BB2          decfsz 0x32,f                          
1AD4  2AC3          goto   0x02C3                         
1AD5  1D3C          btfss  0x3C,0x2                      
1AD6  2AEB          goto   0x02EB                         
1AD7  3010          movlw  0x10                          
1AD8  00B2          movwf  0x32                          
1AD9  0843          movf   0x43,W                        
1ADA  1C23          btfss  0x23,0x0                      
1ADB  3810          iorlw  0x10                          
1ADC  0086          movwf  PORTB
1ADD  300A          movlw  0x0A                           
1ADE  00B3          movwf  0x33                          
1ADF  0BB3          decfsz 0x33,f                          
1AE0  2ADF          goto   0x02DF                         
1AE1  1106          bcf    PORTB,0x2                       
1AE2  3007          movlw  0x07                           
1AE3  00B3          movwf  0x33                          
1AE4  0BB3          decfsz 0x33,f                          
1AE5  2AE4          goto   0x02E4                         
1AE6  0C24          rrf    0x24,W                        
1AE7  0CA3          rrf    0x23,f                          
1AE8  0CA4          rrf    0x24,f                          
1AE9  0BB2          decfsz 0x32,f                          
1AEA  2AD9          goto   0x02D9                         
1AEB  3010          movlw  0x10                          
1AEC  0066          tris   PORTB
1AED  083B          movf   0x3B,W                        
1AEE  00F8          movwf  0x78                          
1AEF  205F          call   0x005F                          
1AF0  0BF8          decfsz 0x78,f                          
1AF1  2AEF          goto   0x02EF                         
1AF2  1DBC          btfss  0x3C,0x3                      
1AF3  2AFA          goto   0x02FA                         
1AF4  1506          bsf    PORTB,0x2                       
1AF5  300A          movlw  0x0A                           
1AF6  00B3          movwf  0x33                          
1AF7  0BB3          decfsz 0x33,f                          
1AF8  2AF7          goto   0x02F7                         
1AF9  1106          bcf    PORTB,0x2                       
1AFA  14F0          bsf    0x70,0x1                      
1AFB  3400          retlw 0x00
1AFC  300F          movlw  0x0F                           
1AFD  0062          option                               
1AFE  3040          movlw  0x40                          
1AFF  0086          movwf  PORTB
1B00  1488          bsf    PORTD,0x1                       
1B01  3014          movlw  0x14                          
1B02  2864          goto   0x0064                          
1B03  2354          call   0x0354                         
1B04  1A3C          btfsc  0x3C,0x4                      
1B05  2B15          goto   0x0315                         
1B06  1DBC          btfss  0x3C,0x3                      
1B07  2377          call   0x0377                         
1B08  0D2A          rlf    0x2A,W                        
1B09  0D2B          rlf    0x2B,W                        
1B0A  00B2          movwf  0x32                          
1B0B  0D32          rlf    0x32,W                        
1B0C  390E          andlw  0x0E                           
1B0D  38A1          iorlw  0xA1                          
1B0E  183C          btfsc  0x3C,0x0                      
1B0F  30A1          movlw  0xA1                          
1B10  192C          btfsc  0x2C,0x2                      
1B11  3AC0          xorlw  0xC0                          
1B12  19BC          btfsc  0x3C,0x3                      
1B13  0823          movf   0x23,W                        
1B14  2391          call   0x0391                         
1B15  23AB          call   0x03AB                         
1B16  0932          comf   0x32,W                        
1B17  00A0          movwf  0x20                          
1B18  1186          bcf    PORTB,0x3                       
1B19  1683          bsf    STATUS,RP0                       
1B1A  1186          bcf    PORTB,0x3                       
1B1B  1283          bcf    STATUS,RP0                       
1B1C  1606          bsf    PORTB,0x4                       
1B1D  2B1E          goto   0x031E                         
1B1E  2B1F          goto   0x031F                         
1B1F  1206          bcf    PORTB,0x4                       
1B20  1683          bsf    STATUS,RP0                       
1B21  1586          bsf    PORTB,0x3                       
1B22  1283          bcf    STATUS,RP0                       
1B23  23AB          call   0x03AB                         
1B24  0932          comf   0x32,W                        
1B25  00A1          movwf  0x21                          
1B26  1606          bsf    PORTB,0x4                       
1B27  2B28          goto   0x0328                         
1B28  2B29          goto   0x0329                         
1B29  1206          bcf    PORTB,0x4                       
1B2A  2B86          goto   0x0386                         
1B2B  14F0          bsf    0x70,0x1                      
1B2C  01B4          clrf   0x34                          
1B2D  193C          btfsc  0x3C,0x2                      
1B2E  2B49          goto   0x0349                         
1B2F  082A          movf   0x2A,W                        
1B30  0543          andwf  0x43,W                        
1B31  1903          btfsc  STATUS,Z                       
1B32  2354          call   0x0354                         
1B33  0823          movf   0x23,W                        
1B34  2391          call   0x0391                         
1B35  0824          movf   0x24,W                        
1B36  2391          call   0x0391                         
1B37  092A          comf   0x2A,W                        
1B38  0543          andwf  0x43,W                        
1B39  1D03          btfss  STATUS,Z                       
1B3A  3400          retlw 0x00
1B3B  2386          call   0x0386                         
1B3C  083B          movf   0x3B,W                        
1B3D  00F8          movwf  0x78                          
1B3E  205F          call   0x005F                          
1B3F  2377          call   0x0377                         
1B40  30A0          movlw  0xA0                          
1B41  2391          call   0x0391                         
1B42  2386          call   0x0386                         
1B43  1C03          btfss  STATUS,C                       
1B44  3400          retlw 0x00
1B45  0BF8          decfsz 0x78,f                          
1B46  2B3E          goto   0x033E                         
1B47  10F0          bcf    0x70,0x1                      
1B48  3400          retlw 0x00
1B49  2354          call   0x0354                         
1B4A  0823          movf   0x23,W                        
1B4B  2391          call   0x0391                         
1B4C  233B          call   0x033B                         
1B4D  19BC          btfsc  0x3C,0x3                      
1B4E  3400          retlw 0x00
1B4F  17B4          bsf    0x34,0x7                      
1B50  2354          call   0x0354                         
1B51  0824          movf   0x24,W                        
1B52  2391          call   0x0391                         
1B53  2B3B          goto   0x033B                         
1B54  2377          call   0x0377                         
1B55  183C          btfsc  0x3C,0x0                      
1B56  2B67          goto   0x0367                         
1B57  1A3C          btfsc  0x3C,0x4                      
1B58  2B70          goto   0x0370                         
1B59  0D2A          rlf    0x2A,W                        
1B5A  0D2B          rlf    0x2B,W                        
1B5B  00B2          movwf  0x32                          
1B5C  0D32          rlf    0x32,W                        
1B5D  390E          andlw  0x0E                           
1B5E  38A0          iorlw  0xA0                          
1B5F  192C          btfsc  0x2C,0x2                      
1B60  3AC0          xorlw  0xC0                          
1B61  2391          call   0x0391                         
1B62  1803          btfsc  STATUS,C                       
1B63  3400          retlw 0x00
1B64  0D34          rlf    0x34,W                        
1B65  0D2A          rlf    0x2A,W                        
1B66  2B91          goto   0x0391                         
1B67  30A0          movlw  0xA0                          
1B68  192C          btfsc  0x2C,0x2                      
1B69  3AC0          xorlw  0xC0                          
1B6A  2391          call   0x0391                         
1B6B  1803          btfsc  STATUS,C                       
1B6C  3400          retlw 0x00
1B6D  0D2A          rlf    0x2A,W                        
1B6E  0D2B          rlf    0x2B,W                        
1B6F  2B61          goto   0x0361                         
1B70  0D34          rlf    0x34,W                        
1B71  0D2A          rlf    0x2A,W                        
1B72  00B2          movwf  0x32                          
1B73  1976          btfsc  0x76,0x2                      
1B74  1403          bsf    STATUS,C                       
1B75  0D32          rlf    0x32,W                        
1B76  2B91          goto   0x0391                         
1B77  1683          bsf    STATUS,RP0                       
1B78  1586          bsf    PORTB,0x3                       
1B79  1283          bcf    STATUS,RP0                       
1B7A  1606          bsf    PORTB,0x4                       
1B7B  3050          movlw  0x50                          
1B7C  18BC          btfsc  0x3C,0x1                      
1B7D  3074          movlw  0x74                          
1B7E  0086          movwf  PORTB
1B7F  1683          bsf    STATUS,RP0                       
1B80  1186          bcf    PORTB,0x3                       
1B81  1283          bcf    STATUS,RP0                       
1B82  2B83          goto   0x0383                         
1B83  2B84          goto   0x0384                         
1B84  1206          bcf    PORTB,0x4                       
1B85  3400          retlw 0x00
1B86  1186          bcf    PORTB,0x3                       
1B87  1683          bsf    STATUS,RP0                       
1B88  1186          bcf    PORTB,0x3                       
1B89  1283          bcf    STATUS,RP0                       
1B8A  1606          bsf    PORTB,0x4                       
1B8B  2B8C          goto   0x038C                         
1B8C  2B8D          goto   0x038D                         
1B8D  1683          bsf    STATUS,RP0                       
1B8E  1586          bsf    PORTB,0x3                       
1B8F  1283          bcf    STATUS,RP0                       
1B90  3400          retlw 0x00
1B91  00B2          movwf  0x32                          
1B92  3008          movlw  0x08                           
1B93  00B3          movwf  0x33                          
1B94  0DB2          rlf    0x32                          
1B95  1186          bcf    PORTB,0x3                       
1B96  1683          bsf    STATUS,RP0                       
1B97  1186          bcf    PORTB,0x3                       
1B98  1803          btfsc  STATUS,C                       
1B99  1586          bsf    PORTB,0x3                       
1B9A  1283          bcf    STATUS,RP0                       
1B9B  0000          nop                                  
1B9C  1606          bsf    PORTB,0x4                       
1B9D  2B9E          goto   0x039E                         
1B9E  2B9F          goto   0x039F                         
1B9F  1206          bcf    PORTB,0x4                       
1BA0  0BB3          decfsz 0x33,f                          
1BA1  2B94          goto   0x0394                         
1BA2  1683          bsf    STATUS,RP0                       
1BA3  1586          bsf    PORTB,0x3                       
1BA4  1283          bcf    STATUS,RP0                       
1BA5  1606          bsf    PORTB,0x4                       
1BA6  1003          bcf    STATUS,C                       
1BA7  1986          btfsc  PORTB,0x3                       
1BA8  1403          bsf    STATUS,C                       
1BA9  1206          bcf    PORTB,0x4                       
1BAA  3400          retlw 0x00
1BAB  3008          movlw  0x08                           
1BAC  00B3          movwf  0x33                          
1BAD  1606          bsf    PORTB,0x4                       
1BAE  1003          bcf    STATUS,C                       
1BAF  1986          btfsc  PORTB,0x3                       
1BB0  1403          bsf    STATUS,C                       
1BB1  1206          bcf    PORTB,0x4                       
1BB2  0DB2          rlf    0x32,f                          
1BB3  0BB3          decfsz 0x33,f                          
1BB4  2BAD          goto   0x03AD                         
1BB5  3400          retlw 0x00
1BB6  3022          movlw  0x22                          
1BB7  0066          tris   PORTB
1BB8  3065          movlw  0x65                          
1BB9  0086          movwf  PORTB
1BBA  300F          movlw  0x0F                           
1BBB  0062          option                               
1BBC  3014          movlw  0x14                          
1BBD  2064          call   0x0064                          
1BBE  1976          btfsc  0x76,0x2                      
1BBF  192C          btfsc  0x2C,0x2                      
1BC0  3400          retlw 0x00
1BC1  1006          bcf    PORTB,0x0                       
1BC2  3003          movlw  0x03                           
1BC3  1C3C          btfss  0x3C,0x0                      
1BC4  2424          call   0x0424                         
1BC5  240B          call   0x040B                         
1BC6  2C2B          goto   0x042B                         
1BC7  192C          btfsc  0x2C,0x2                      
1BC8  2BCE          goto   0x03CE                         
1BC9  2418          call   0x0418                         
1BCA  00A0          movwf  0x20                          
1BCB  2418          call   0x0418                         
1BCC  00A1          movwf  0x21                          
1BCD  2855          goto   0x0055                          
1BCE  1006          bcf    PORTB,0x0                       
1BCF  3005          movlw  0x05                           
1BD0  240B          call   0x040B                         
1BD1  2418          call   0x0418                         
1BD2  00A0          movwf  0x20                          
1BD3  01A1          clrf   0x21                          
1BD4  1406          bsf    PORTB,0x0                       
1BD5  2855          goto   0x0055                          
1BD6  14F0          bsf    0x70,0x1                      
1BD7  192C          btfsc  0x2C,0x2                      
1BD8  2C01          goto   0x0401                         
1BD9  082A          movf   0x2A,W                        
1BDA  0543          andwf  0x43,W                        
1BDB  1D03          btfss  STATUS,Z                       
1BDC  2BE7          goto   0x03E7                         
1BDD  1006          bcf    PORTB,0x0                       
1BDE  3006          movlw  0x06                           
1BDF  240B          call   0x040B                         
1BE0  1406          bsf    PORTB,0x0                       
1BE1  3002          movlw  0x02                           
1BE2  1C3C          btfss  0x3C,0x0                      
1BE3  2424          call   0x0424                         
1BE4  1006          bcf    PORTB,0x0                       
1BE5  240B          call   0x040B                         
1BE6  242B          call   0x042B                         
1BE7  0823          movf   0x23,W                        
1BE8  240B          call   0x040B                         
1BE9  0824          movf   0x24,W                        
1BEA  240B          call   0x040B                         
1BEB  092A          comf   0x2A,W                        
1BEC  0543          andwf  0x43,W                        
1BED  1D03          btfss  STATUS,Z                       
1BEE  3400          retlw 0x00
1BEF  1406          bsf    PORTB,0x0                       
1BF0  083B          movf   0x3B,W                        
1BF1  00F8          movwf  0x78                          
1BF2  205F          call   0x005F                          
1BF3  193C          btfsc  0x3C,0x2                      
1BF4  2BFC          goto   0x3FC                         
1BF5  1006          bcf    PORTB,0x0                       
1BF6  3005          movlw  0x05                           
1BF7  240B          call   0x040B                         
1BF8  2418          call   0x0418                         
1BF9  1406          bsf    PORTB,0x0                       
1BFA  1C32          btfss  0x32,0x0                      
1BFB  3400          retlw 0x00
1BFC  0BF8          decfsz 0x78                          
1BFD  2BF2          goto   0x03F2                         
1BFE  1D3C          btfss  0x3C,0x2                      
1BFF  10F0          bcf    0x70,0x1                      
1C00  3400          retlw 0x00
1C01  1006          bcf    PORTB,0x0                       
1C02  3006          movlw  0x06                           
1C03  240B          call   0x040B                         
1C04  1406          bsf    PORTB,0x0                       
1C05  3001          movlw  0x01                           
1C06  1006          bcf    PORTB,0x0                       
1C07  240B          call   0x040B                         
1C08  0823          movf   0x23,W                        
1C09  240B          call   0x040B                         
1C0A  2BEF          goto   0x03EF                         
1C0B  00B2          movwf  0x32                          
1C0C  3008          movlw  0x08                           
1C0D  00B3          movwf  0x33                          
1C0E  1186          bcf    PORTB,0x3                       
1C0F  1BB2          btfsc  0x32,0x7                      
1C10  1586          bsf    PORTB,0x3                       
1C11  0DB2          rlf    0x32,f                          
1C12  1606          bsf    PORTB,0x4                       
1C13  1206          bcf    PORTB,0x4                       
1C14  0BB3          decfsz 0x33,f                          
1C15  2C0E          goto   0x040E                         
1C16  1186          bcf    PORTB,0x3                       
1C17  3400          retlw 0x00
1C18  3008          movlw  0x08                           
1C19  00B3          movwf  0x33                          
1C1A  1003          bcf    STATUS,C                       
1C1B  1886          btfsc  PORTB,0x1                       
1C1C  1403          bsf    STATUS,C                       
1C1D  0DB2          rlf    0x32                          
1C1E  1606          bsf    PORTB,0x4                       
1C1F  1206          bcf    PORTB,0x4                       
1C20  0BB3          decfsz 0x33,f                          
1C21  2C1A          goto   0x041A                         
1C22  0832          movf   0x32,W                        
1C23  0008          return                               
1C24  1BAA          btfsc  0x2A,0x7                      
1C25  3808          iorlw  0x08                           
1C26  182B          btfsc  0x2B,0x0                      
1C27  3810          iorlw  0x10                          
1C28  18AB          btfsc  0x2B,0x1                      
1C29  3820          iorlw  0x20                          
1C2A  0008          return                               
1C2B  1CBC          btfss  0x3C,0x1                      
1C2C  2C31          goto   0x0431                         
1C2D  0D2B          rlf    0x2B,W                        
1C2E  0D2C          rlf    0x2C,W                        
1C2F  3907          andlw  0x07                           
1C30  240B          call   0x040B                         
1C31  1C3C          btfss  0x3C,0x0                      
1C32  2C36          goto   0x0436                         
1C33  0D2A          rlf    0x2A,W                        
1C34  0D2B          rlf    0x2B,W                        
1C35  240B          call   0x040B                         
1C36  1003          bcf    STATUS,C                       
1C37  0D2A          rlf    0x2A,W                        
1C38  2C0B          goto   0x040B                         
1C39  3024          movlw  0x24                          
1C3A  0065          tris   PORTA
1C3B  3020          movlw  0x20                          
1C3C  1C3D          btfss  0x3D,0x0                      
1C3D  0066          tris   PORTB
1C3E  3050          movlw  0x50                          
1C3F  193D          btfsc  0x3D,0x2                      
1C40  3040          movlw  0x40                          
1C41  0086          movwf  PORTB
1C42  3014          movlw  0x14                          
1C43  2064          call   0x0064                          
1C44  3098          movlw  0x98                          
1C45  00B3          movwf  0x33                          
1C46  2493          call   0x0493                         
1C47  1006          bcf    PORTB,0x0                       
1C48  3400          retlw 0x00
1C49  3090          movlw  0x90                          
1C4A  00B3          movwf  0x33                          
1C4B  2493          call   0x0493                         
1C4C  1006          bcf    PORTB,0x0                       
1C4D  083A          movf   0x3A,W                        
1C4E  1406          bsf    PORTB,0x0                       
1C4F  2064          call   0x0064                          
1C50  1006          bcf    PORTB,0x0                       
1C51  3400          retlw 0x00
1C52  1035          bcf    0x35,0x0                      
1C53  24A8          call   0x04A8                         
1C54  30C0          movlw  0xC0                          
1C55  04B3          iorwf  0x33                          
1C56  2493          call   0x0493                         
1C57  3010          movlw  0x10                          
1C58  00B4          movwf  0x34                          
1C59  1486          bsf    PORTB,0x1                       
1C5A  1003          bcf    STATUS,C                       
1C5B  1086          bcf    PORTB,0x1                       
1C5C  1905          btfsc  PORTA,0x2                       
1C5D  1403          bsf    STATUS,C                       
1C5E  0DA0          rlf    0x20,f                          
1C5F  0DA1          rlf    0x21,f                          
1C60  0BB4          decfsz 0x34,f                          
1C61  2C59          goto   0x0459                         
1C62  1006          bcf    PORTB,0x0                       
1C63  1CBD          btfss  0x3D,0x1                      
1C64  2855          goto   0x0055                          
1C65  0820          movf   0x20,W                        
1C66  00B2          movwf  0x32                          
1C67  0821          movf   0x21,W                        
1C68  00A0          movwf  0x20                          
1C69  0832          movf   0x32,W                        
1C6A  00A1          movwf  0x21                          
1C6B  2855          goto   0x0055                          
1C6C  1435          bsf    0x35,0x0                      
1C6D  24A8          call   0x04A8                         
1C6E  30A0          movlw  0xA0                          
1C6F  04B3          iorwf  0x33,f                          
1C70  2493          call   0x0493                         
1C71  0824          movf   0x24,W                        
1C72  00B3          movwf  0x33                          
1C73  0823          movf   0x23,W                        
1C74  00B2          movwf  0x32                          
1C75  3010          movlw  0x10                          
1C76  18BD          btfsc  0x3D,0x1                      
1C77  3008          movlw  0x08                           
1C78  2496          call   0x0496                         
1C79  1006          bcf    PORTB,0x0                       
1C7A  14F0          bsf    0x70,0x1                      
1C7B  2488          call   0x0488                         
1C7C  1CBD          btfss  0x3D,0x1                      
1C7D  3400          retlw 0x00
1C7E  1035          bcf    0x35,0x0                      
1C7F  24A8          call   0x04A8                         
1C80  30A0          movlw  0xA0                          
1C81  04B3          iorwf  0x33                          
1C82  2493          call   0x0493                         
1C83  0823          movf   0x23,W                        
1C84  00B3          movwf  0x33                          
1C85  3008          movlw  0x08                           
1C86  2496          call   0x0496                         
1C87  1006          bcf    PORTB,0x0                       
1C88  083B          movf   0x3B,W                        
1C89  00F8          movwf  0x78                          
1C8A  1406          bsf    PORTB,0x0                       
1C8B  205F          call   0x005F                          
1C8C  1905          btfsc  PORTA,0x2                       
1C8D  2C91          goto   0x0491                         
1C8E  0BF8          decfsz 0x78,f                          
1C8F  2C8B          goto   0x048B                         
1C90  10F0          bcf    0x70,0x1                      
1C91  1006          bcf    PORTB,0x0                       
1C92  3400          retlw 0x00
1C93  1406          bsf    PORTB,0x0                       
1C94  3003          movlw  0x03                           
1C95  073C          addwf  0x3C,W                        
1C96  00B4          movwf  0x34                          
1C97  1106          bcf    PORTB,0x2                       
1C98  1BB3          btfsc  0x33,0x7                      
1C99  1506          bsf    PORTB,0x2                       
1C9A  1486          bsf    PORTB,0x1                       
1C9B  0DB2          rlf    0x32,f                          
1C9C  0DB3          rlf    0x33,f                          
1C9D  1086          bcf    PORTB,0x1                       
1C9E  0BB4          decfsz 0x34,f                          
1C9F  2C97          goto   0x0497                         
1CA0  1CBD          btfss  0x3D,0x1                      
1CA1  3400          retlw 0x00
1CA2  1106          bcf    PORTB,0x2                       
1CA3  1835          btfsc  0x35,0x0                      
1CA4  1506          bsf    PORTB,0x2                       
1CA5  1486          bsf    PORTB,0x1                       
1CA6  1086          bcf    PORTB,0x1                       
1CA7  3400          retlw 0x00
1CA8  082B          movf   0x2B,W                        
1CA9  00B3          movwf  0x33                          
1CAA  082A          movf   0x2A,W                        
1CAB  00B2          movwf  0x32                          
1CAC  300D          movlw  0x0D                           
1CAD  00B4          movwf  0x34                          
1CAE  083C          movf   0x3C,W                        
1CAF  02B4          subwf  0x34,f                          
1CB0  0DB2          rlf    0x32,f                          
1CB1  0DB3          rlf    0x33,f                          
1CB2  0BB4          decfsz 0x34,f                          
1CB3  2CB0          goto   0x04B0                         
1CB4  301F          movlw  0x1F                          
1CB5  05B3          andwf  0x33                          
1CB6  3400          retlw 0x00
1CB7  3004          movlw  0x4                           
1CB8  0067          tris   PORTC
1CB9  1688          bsf    PORTD,0x5                       
1CBA  1687          bsf    PORTC,0x5                       
1CBB  3000          movlw  0x00                           
1CBC  2CCC          goto   0x04CC                         
1CBD  3004          movlw  0x04                           
1CBE  0066          tris   PORTB
1CBF  0186          clrf   PORTB
1CC0  3040          movlw  0x40                          
1CC1  00AD          movwf  0x2D                          
1CC2  01AE          clrf   0x2E                          
1CC3  2069          call   0x0069                          
1CC4  3014          movlw  0x14                          
1CC5  2064          call   0x0064                          
1CC6  1406          bsf    PORTB,0x0                       
1CC7  2CD1          goto   0x04D1                         
1CC8  3001          movlw  0x01                           
1CC9  0067          tris   PORTC
1CCA  1509          bsf    PORTE,0x2                       
1CCB  3004          movlw  0x04                           
1CCC  00AD          movwf  0x2D                          
1CCD  01AE          clrf   0x2E                          
1CCE  2069          call   0x0069                          
1CCF  3014          movlw  0x14                          
1CD0  2064          call   0x0064                          
1CD1  17AE          bsf    0x2E,0x7                      
1CD2  2069          call   0x0069                          
1CD3  3014          movlw  0x14                          
1CD4  2064          call   0x0064                          
1CD5  1370          bcf    0x70,0x6                      
1CD6  0823          movf   0x23,W                        
1CD7  00B2          movwf  0x32                          
1CD8  0824          movf   0x24,W                        
1CD9  00B3          movwf  0x33                          
1CDA  3000          movlw  0x00                           
1CDB  2048          call   0x0048                          
1CDC  300E          movlw  0x0E                           
1CDD  00A4          movwf  0x24                          
1CDE  1003          bcf    STATUS,C                       
1CDF  0D2A          rlf    0x2A,W                        
1CE0  00A3          movwf  0x23                          
1CE1  204F          call   0x004F                          
1CE2  3000          movlw  0x00                           
1CE3  2048          call   0x0048                          
1CE4  306E          movlw  0x6E                          
1CE5  00A4          movwf  0x24                          
1CE6  30F6          movlw  0xF6                          
1CE7  00A3          movwf  0x23                          
1CE8  204F          call   0x004F                          
1CE9  3000          movlw  0x00                           
1CEA  2048          call   0x0048                          
1CEB  300E          movlw  0x0E                           
1CEC  00A4          movwf  0x24                          
1CED  0D2A          rlf    0x2A,W                        
1CEE  0D2B          rlf    0x2B,W                        
1CEF  00A3          movwf  0x23                          
1CF0  204F          call   0x004F                          
1CF1  3000          movlw  0x00                           
1CF2  2048          call   0x0048                          
1CF3  306E          movlw  0x6E                          
1CF4  00A4          movwf  0x24                          
1CF5  30F7          movlw  0xF7                          
1CF6  00A3          movwf  0x23                          
1CF7  204F          call   0x004F                          
1CF8  3000          movlw  0x00                           
1CF9  2048          call   0x0048                          
1CFA  300E          movlw  0x0E                           
1CFB  00A4          movwf  0x24                          
1CFC  0D2B          rlf    0x2B,W                        
1CFD  0D2C          rlf    0x2C,W                        
1CFE  3903          andlw  0x03                           
1CFF  18AC          btfsc  0x2C,0x1                      
1D00  2D04          goto   0x0504                         
1D01  192C          btfsc  0x2C,0x2                      
1D02  383C          iorlw  0x3C                          
1D03  2D07          goto   0x0507                         
1D04  3820          iorlw  0x20                          
1D05  1D2C          btfss  0x2C,0x2                      
1D06  3810          iorlw  0x10                          
1D07  00A3          movwf  0x23                          
1D08  204F          call   0x004F                          
1D09  3000          movlw  0x0                           
1D0A  2048          call   0x0048                          
1D0B  306E          movlw  0x6E                          
1D0C  00A4          movwf  0x24                          
1D0D  30F8          movlw  0xF8                          
1D0E  00A3          movwf  0x23                          
1D0F  204F          call   0x004F                          
1D10  0832          movf   0x32,W                        
1D11  00A3          movwf  0x23                          
1D12  0833          movf   0x33,W                        
1D13  00A4          movwf  0x24                          
1D14  3400          retlw 0x00
1D15  1976          btfsc  0x76,0x2                      
1D16  3400          retlw 0x00
1D17  3009          movlw  0x09                           
1D18  2048          call   0x0048                          
1D19  2041          call   0x0041                          
1D1A  0821          movf   0x21,W                        
1D1B  00A0          movwf  0x20                          
1D1C  3009          movlw  0x09                           
1D1D  2048          call   0x0048                          
1D1E  2041          call   0x0041                          
1D1F  2855          goto   0x0055                          
1D20  083B          movf   0x3B,W                        
1D21  00F8          movwf  0x78                          
1D22  300C          movlw  0x0C                           
1D23  2048          call   0x0048                          
1D24  204F          call   0x004F                          
1D25  3009          movlw  0x09                           
1D26  18F0          btfsc  0x70,0x1                      
1D27  3008          movlw  0x08                           
1D28  1770          bsf    0x70,0x6                      
1D29  2048          call   0x0048                          
1D2A  1370          bcf    0x70,0x6                      
1D2B  2041          call   0x0041                          
1D2C  18F0          btfsc  0x70,0x1                      
1D2D  2D36          goto   0x0536                         
1D2E  0821          movf   0x21,W                        
1D2F  00A0          movwf  0x20                          
1D30  300A          movlw  0x0A                           
1D31  2048          call   0x0048                          
1D32  2041          call   0x0041                          
1D33  205A          call   0x005A                          
1D34  1903          btfsc  STATUS,Z                       
1D35  2D39          goto   0x0539                         
1D36  0BF8          decfsz 0x78,f                          
1D37  2D22          goto   L0x0522
1D38  3400          retlw 0x00
1D39  14F0          bsf    0x70,0x1                      
1D3A  083C          movf   0x3C,W                        
1D3B  00F9          movwf  0x79                          
1D3C  0378          decf   0x78,W                        
1D3D  023B          subwf  0x3B,W                        
1D3E  01F8          clrf   0x78                          
1D3F  08F9          movf   0x79,f                          
1D40  1903          btfsc  STATUS,Z                       
1D41  2D45          goto   0x0545                         
1D42  07F8          addwf  0x78,f                          
1D43  03F9          decf   0x79,f                          
1D44  2D3F          goto   0x053F                         
1D45  083D          movf   0x3D,W                        
1D46  07F8          addwf  0x78,f                          
1D47  1903          btfsc  STATUS,Z                       
1D48  3400          retlw 0x00
1D49  2D22          goto   L0x0522
1D4A  1606          bsf    PORTB,0x4                       
1D4B  1206          bcf    PORTB,0x4                       
1D4C  1606          bsf    PORTB,0x4                       
1D4D  1206          bcf    PORTB,0x4                       
1D4E  1606          bsf    PORTB,0x4                       
1D4F  1206          bcf    PORTB,0x4                       
1D50  1606          bsf    PORTB,0x4                       
1D51  1206          bcf    PORTB,0x4                       
1D52  1606          bsf    PORTB,0x4                       
1D53  1206          bcf    PORTB,0x4                       
1D54  1606          bsf    PORTB,0x4                       
1D55  1206          bcf    PORTB,0x4                       
1D56  1606          bsf    PORTB,0x4                       
1D57  1206          bcf    PORTB,0x4                       
1D58  1606          bsf    PORTB,0x4                       
1D59  1206          bcf    PORTB,0x4                       
1D5A  1683          bsf    STATUS,RP0                       
1D5B  1686          bsf    PORTB,0x5                       
1D5C  1283          bcf    STATUS,RP0                       
1D5D  1606          bsf    PORTB,0x4                       
1D5E  1A86          btfsc  PORTB,0x5                       
1D5F  1421          bsf    0x21,0x0                      
1D60  1206          bcf    PORTB,0x4                       
1D61  1606          bsf    PORTB,0x4                       
1D62  1A86          btfsc  PORTB,0x5                       
1D63  14A1          bsf    0x21,0x1                      
1D64  1206          bcf    PORTB,0x4                       
1D65  1606          bsf    PORTB,0x4                       
1D66  1A86          btfsc  PORTB,0x5                       
1D67  1521          bsf    0x21,0x2                      
1D68  1206          bcf    PORTB,0x4                       
1D69  1606          bsf    PORTB,0x4                       
1D6A  1A86          btfsc  PORTB,0x5                       
1D6B  15A1          bsf    0x21,0x3                      
1D6C  1206          bcf    PORTB,0x4                       
1D6D  1606          bsf    PORTB,0x4                       
1D6E  1A86          btfsc  PORTB,0x5                       
1D6F  1621          bsf    0x21,0x4                      
1D70  1206          bcf    PORTB,0x4                       
1D71  1606          bsf    PORTB,0x4                       
1D72  1A86          btfsc  PORTB,0x5                       
1D73  16A1          bsf    0x21,0x5                      
1D74  1206          bcf    PORTB,0x4                       
1D75  1606          bsf    PORTB,0x4                       
1D76  1A86          btfsc  PORTB,0x5                       
1D77  1721          bsf    0x21,0x6                      
1D78  1206          bcf    PORTB,0x4                       
1D79  1606          bsf    PORTB,0x4                       
1D7A  1A86          btfsc  PORTB,0x5                       
1D7B  17A1          bsf    0x21,0x7                      
1D7C  1206          bcf    PORTB,0x4                       
1D7D  1286          bcf    PORTB,0x5                       
1D7E  1683          bsf    STATUS,RP0                       
1D7F  1286          bcf    PORTB,0x5                       
1D80  1283          bcf    STATUS,RP0                       
1D81  3400          retlw 0x00
1D82  1708          bsf    PORTD,0x6                       
1D83  1308          bcf    PORTD,0x6                       
1D84  1708          bsf    PORTD,0x6                       
1D85  1308          bcf    PORTD,0x6                       
1D86  1708          bsf    PORTD,0x6                       
1D87  1308          bcf    PORTD,0x6                       
1D88  1708          bsf    PORTD,0x6                       
1D89  1308          bcf    PORTD,0x6                       
1D8A  1708          bsf    PORTD,0x6                       
1D8B  1308          bcf    PORTD,0x6                       
1D8C  1708          bsf    PORTD,0x6                       
1D8D  1308          bcf    PORTD,0x6                       
1D8E  1708          bsf    PORTD,0x6                       
1D8F  1308          bcf    PORTD,0x6                       
1D90  1708          bsf    PORTD,0x6                       
1D91  1308          bcf    PORTD,0x6                       
1D92  1683          bsf    STATUS,RP0                       
1D93  1485          bsf    PORTA,0x1                       
1D94  1283          bcf    STATUS,RP0                       
1D95  1708          bsf    PORTD,0x6                       
1D96  1885          btfsc  PORTA,0x1                       
1D97  1421          bsf    0x21,0x0                      
1D98  1308          bcf    PORTD,0x6                       
1D99  1708          bsf    PORTD,0x6                       
1D9A  1885          btfsc  PORTA,0x1                       
1D9B  14A1          bsf    0x21,0x1                      
1D9C  1308          bcf    PORTD,0x6                       
1D9D  1708          bsf    PORTD,0x6                       
1D9E  1885          btfsc  PORTA,0x1                       
1D9F  1521          bsf    0x21,0x2                      
1DA0  1308          bcf    PORTD,0x6                       
1DA1  1708          bsf    PORTD,0x6                       
1DA2  1885          btfsc  PORTA,0x1                       
1DA3  15A1          bsf    0x21,0x3                      
1DA4  1308          bcf    PORTD,0x6                       
1DA5  1708          bsf    PORTD,0x6                       
1DA6  1885          btfsc  PORTA,0x1                       
1DA7  1621          bsf    0x21,0x4                      
1DA8  1308          bcf    PORTD,0x6                       
1DA9  1708          bsf    PORTD,0x6                       
1DAA  1885          btfsc  PORTA,0x1                       
1DAB  16A1          bsf    0x21,0x5                      
1DAC  1308          bcf    PORTD,0x6                       
1DAD  1708          bsf    PORTD,0x6                       
1DAE  1885          btfsc  PORTA,0x1                       
1DAF  1721          bsf    0x21,0x6                      
1DB0  1308          bcf    PORTD,0x6                       
1DB1  1708          bsf    PORTD,0x6                       
1DB2  1885          btfsc  PORTA,0x1                       
1DB3  17A1          bsf    0x21,0x7                      
1DB4  1308          bcf    PORTD,0x6                       
1DB5  1085          bcf    PORTA,0x1                       
1DB6  1683          bsf    STATUS,RP0                       
1DB7  1085          bcf    PORTA,0x1                       
1DB8  1283          bcf    STATUS,RP0                       
1DB9  3400          retlw 0x00
1DBA  3030          movlw  0x30                          
1DBB  0486          iorwf  PORTB,f
1DBC  1C26          btfss  0x26,0x0                      
1DBD  1286          bcf    PORTB,0x5                       
1DBE  1206          bcf    PORTB,0x4                       
1DBF  0486          iorwf  PORTB,f
1DC0  1CA6          btfss  0x26,0x1                      
1DC1  1286          bcf    PORTB,0x5                       
1DC2  1206          bcf    PORTB,0x4                       
1DC3  0486          iorwf  PORTB,f
1DC4  1D26          btfss  0x26,0x2                      
1DC5  1286          bcf    PORTB,0x5                       
1DC6  1206          bcf    PORTB,0x4                       
1DC7  0486          iorwf  PORTB,f
1DC8  1DA6          btfss  0x26,0x3                      
1DC9  1286          bcf    PORTB,0x5                       
1DCA  1B70          btfsc  0x70,0x6                      
1DCB  205F          call   0x005F                          
1DCC  1206          bcf    PORTB,0x4                       
1DCD  1286          bcf    PORTB,0x5                       
1DCE  3400          retlw 0x00
1DCF  3042          movlw  0x42                          
1DD0  0485          iorwf PORTA,f
1DD1  0488          iorwf  PORTD,f
1DD2  1C26          btfss  0x26,0x0                      
1DD3  1085          bcf    PORTA,0x1                       
1DD4  1308          bcf    PORTD,0x6                       
1DD5  0485          iorwf PORTA,f
1DD6  0488          iorwf  PORTD
1DD7  1CA6          btfss  0x26,0x1                      
1DD8  1085          bcf    PORTA,0x1                       
1DD9  1308          bcf    PORTD,0x6                       
1DDA  0485          iorwf PORTA,f
1DDB  0488          iorwf  PORTD,f
1DDC  1D26          btfss  0x26,0x2                      
1DDD  1085          bcf    PORTA,0x1                       
1DDE  1308          bcf    PORTD,0x6                       
1DDF  0485          iorwf PORTA,f
1DE0  0488          iorwf  PORTD,f
1DE1  1DA6          btfss  0x26,0x3                      
1DE2  1085          bcf    PORTA,0x1                       
1DE3  1B70          btfsc  0x70,0x6                      
1DE4  205F          call   0x005F                          
1DE5  1308          bcf    PORTD,0x6                       
1DE6  1085          bcf    PORTA,0x1                       
1DE7  3400          retlw 0x00
1DE8  3030          movlw  0x30                          
1DE9  0486          iorwf  PORTB,f
1DEA  1C23          btfss  0x23,0x0                      
1DEB  1286          bcf    PORTB,0x5                       
1DEC  1206          bcf    PORTB,0x4                       
1DED  0486          iorwf  PORTB,f
1DEE  1CA3          btfss  0x23,0x1                      
1DEF  1286          bcf    PORTB,0x5                       
1DF0  1206          bcf    PORTB,0x4                       
1DF1  0486          iorwf  PORTB,f
1DF2  1D23          btfss  0x23,0x2                      
1DF3  1286          bcf    PORTB,0x5                       
1DF4  1206          bcf    PORTB,0x4                       
1DF5  0486          iorwf  PORTB,f
1DF6  1DA3          btfss  0x23,0x3                      
1DF7  1286          bcf    PORTB,0x5                       
1DF8  1206          bcf    PORTB,0x4                       
1DF9  0486          iorwf  PORTB,f
1DFA  1E23          btfss  0x23,0x4                      
1DFB  1286          bcf    PORTB,0x5                       
1DFC  1206          bcf    PORTB,0x4                       
1DFD  0486          iorwf  PORTB,f
1DFE  1EA3          btfss  0x23,0x5                      
1DFF  1286          bcf    PORTB,0x5                       
1E00  1206          bcf    PORTB,0x4                       
1E01  0486          iorwf  PORTB,f
1E02  1F23          btfss  0x23,0x6                      
1E03  1286          bcf    PORTB,0x5                       
1E04  1206          bcf    PORTB,0x4                       
1E05  0486          iorwf  PORTB,f
1E06  1FA3          btfss  0x23,0x7                      
1E07  1286          bcf    PORTB,0x5                       
1E08  1206          bcf    PORTB,0x4                       
1E09  0486          iorwf  PORTB,f
1E0A  1C24          btfss  0x24,0x0                      
1E0B  1286          bcf    PORTB,0x5                       
1E0C  1206          bcf    PORTB,0x4                       
1E0D  0486          iorwf  PORTB,f
1E0E  1CA4          btfss  0x24,0x1                      
1E0F  1286          bcf    PORTB,0x5                       
1E10  1206          bcf    PORTB,0x4                       
1E11  0486          iorwf  PORTB,f
1E12  1D24          btfss  0x24,0x2                      
1E13  1286          bcf    PORTB,0x5                       
1E14  1206          bcf    PORTB,0x4                       
1E15  0486          iorwf  PORTB,f
1E16  1DA4          btfss  0x24,0x3                      
1E17  1286          bcf    PORTB,0x5                       
1E18  1206          bcf    PORTB,0x4                       
1E19  0486          iorwf  PORTB,f
1E1A  1E24          btfss  0x24,0x4                      
1E1B  1286          bcf    PORTB,0x5                       
1E1C  1206          bcf    PORTB,0x4                       
1E1D  0486          iorwf  PORTB,f
1E1E  1EA4          btfss  0x24,0x5                      
1E1F  1286          bcf    PORTB,0x5                       
1E20  1206          bcf    PORTB,0x4                       
1E21  0486          iorwf  PORTB,f
1E22  1F24          btfss  0x24,0x6                      
1E23  1286          bcf    PORTB,0x5                       
1E24  1206          bcf    PORTB,0x4                       
1E25  0486          iorwf  PORTB,f
1E26  1FA4          btfss  0x24,0x7                      
1E27  1286          bcf    PORTB,0x5                       
1E28  1206          bcf    PORTB,0x4                       
1E29  1286          bcf    PORTB,0x5                       
1E2A  3400          retlw 0x00
1E2B  3042          movlw  0x42                          
1E2C  0485          iorwf PORTA,f
1E2D  0488          iorwf  PORTD,f
1E2E  1C23          btfss  0x23,0x0                      
1E2F  1085          bcf    PORTA,0x1                       
1E30  1308          bcf    PORTD,0x6                       
1E31  0485          iorwf PORTA,f
1E32  0488          iorwf  PORTD,f
1E33  1CA3          btfss  0x23,0x1                      
1E34  1085          bcf    PORTA,0x1                       
1E35  1308          bcf    PORTD,0x6                       
1E36  0485          iorwf PORTA,f
1E37  0488          iorwf  PORTD,f
1E38  1D23          btfss  0x23,0x2                      
1E39  1085          bcf    PORTA,0x1                       
1E3A  1308          bcf    PORTD,0x6                       
1E3B  0485          iorwf PORTA,f
1E3C  0488          iorwf  PORTD,f
1E3D  1DA3          btfss  0x23,0x3                      
1E3E  1085          bcf    PORTA,0x1                       
1E3F  1308          bcf    PORTD,0x6                       
1E40  0485          iorwf PORTA,f
1E41  0488          iorwf  PORTD,f
1E42  1E23          btfss  0x23,0x4                      
1E43  1085          bcf    PORTA,0x1                       
1E44  1308          bcf    PORTD,0x6                       
1E45  0485          iorwf PORTA,f
1E46  0488          iorwf  PORTD,f
1E47  1EA3          btfss  0x23,0x5                      
1E48  1085          bcf    PORTA,0x1                       
1E49  1308          bcf    PORTD,0x6                       
1E4A  0485          iorwf PORTA,f
1E4B  0488          iorwf  PORTD,f
1E4C  1F23          btfss  0x23,0x6                      
1E4D  1085          bcf    PORTA,0x1                       
1E4E  1308          bcf    PORTD,0x6                       
1E4F  0485          iorwf PORTA,f
1E50  0488          iorwf  PORTD,f
1E51  1FA3          btfss  0x23,0x7                      
1E52  1085          bcf    PORTA,0x1                       
1E53  1308          bcf    PORTD,0x6                       
1E54  0485          iorwf PORTA,f
1E55  0488          iorwf  PORTD,f
1E56  1C24          btfss  0x24,0x0                      
1E57  1085          bcf    PORTA,0x1                       
1E58  1308          bcf    PORTD,0x6                       
1E59  0485          iorwf PORTA,f
1E5A  0488          iorwf  PORTD,f
1E5B  1CA4          btfss  0x24,0x1                      
1E5C  1085          bcf    PORTA,0x1                       
1E5D  1308          bcf    PORTD,0x6                       
1E5E  0485          iorwf PORTA,f
1E5F  0488          iorwf  PORTD,f
1E60  1D24          btfss  0x24,0x2                      
1E61  1085          bcf    PORTA,0x1                       
1E62  1308          bcf    PORTD,0x6                       
1E63  0485          iorwf PORTA,f
1E64  0488          iorwf  PORTD,f
1E65  1DA4          btfss  0x24,0x3                      
1E66  1085          bcf    PORTA,0x1                       
1E67  1308          bcf    PORTD,0x6                       
1E68  0485          iorwf PORTA,f
1E69  0488          iorwf  PORTD,f
1E6A  1E24          btfss  0x24,0x4                      
1E6B  1085          bcf    PORTA,0x1                       
1E6C  1308          bcf    PORTD,0x6                       
1E6D  0485          iorwf PORTA,f
1E6E  0488          iorwf  PORTD,f
1E6F  1EA4          btfss  0x24,0x5                      
1E70  1085          bcf    PORTA,0x1                       
1E71  1308          bcf    PORTD,0x6                       
1E72  0485          iorwf PORTA,f
1E73  0488          iorwf  PORTD,f
1E74  1F24          btfss  0x24,0x6                      
1E75  1085          bcf    PORTA,0x1                       
1E76  1308          bcf    PORTD,0x6                       
1E77  0485          iorwf PORTA,f
1E78  0488          iorwf  PORTD,f
1E79  1FA4          btfss  0x24,0x7                      
1E7A  1085          bcf    PORTA,0x1                       
1E7B  1308          bcf    PORTD,0x6                       
1E7C  1085          bcf    PORTA,0x1                       
1E7D  3400          retlw 0x00
1E7E  300F          movlw  0xF                           
1E7F  0062          option                               
1E80  3040          movlw  0x40                          
1E81  193C          btfsc  0x3C,0x2                      
1E82  3804          iorlw  0x04                           
1E83  0086          movwf  PORTB,f
1E84  1DBC          btfss  0x3C,0x3                      
1E85  1105          bcf    PORTA,0x2                       
1E86  19BC          btfsc  0x3C,0x3                      
1E87  1505          bsf    PORTA,0x2                       
1E88  3014          movlw  0x14                          
1E89  2864          goto   0x0064                          
1E8A  082A          movf   0x2A,W                        
1E8B  0543          andwf  0x43,W                        
1E8C  1D03          btfss  STATUS,Z                       
1E8D  2E94          goto   0x0694                         
1E8E  26D7          call   0x06D7                         
1E8F  26F2          call   0x06F2                         
1E90  30A7          movlw  0xA7                          
1E91  182C          btfsc  0x2C,0x0                      
1E92  3808          iorlw  0x08                           
1E93  2705          call   0x0705                         
1E94  272F          call   0x072F                         
1E95  0932          comf   0x32,W                        
1E96  00A0          movwf  0x20                          
1E97  1006          bcf    PORTB,0x0                       
1E98  1683          bsf    STATUS,RP0                       
1E99  1006          bcf    PORTB,0x0                       
1E9A  1283          bcf    STATUS,RP0                       
1E9B  1486          bsf    PORTB,0x1                       
1E9C  2E9D          goto   0x069D                         
1E9D  2E9E          goto   0x069E                         
1E9E  1086          bcf    PORTB,0x1                       
1E9F  1683          bsf    STATUS,RP0                       
1EA0  1406          bsf    PORTB,0x0                       
1EA1  1283          bcf    STATUS,RP0                       
1EA2  272F          call   0x072F                         
1EA3  0932          comf   0x32,W                        
1EA4  00A1          movwf  0x21                          
1EA5  092A          comf   0x2A,W                        
1EA6  0543          andwf  0x43,W                        
1EA7  1903          btfsc  STATUS,Z                       
1EA8  2EB5          goto   0x06B5                         
1EA9  1006          bcf    PORTB,0x0                       
1EAA  1683          bsf    STATUS,RP0                       
1EAB  1006          bcf    PORTB,0x0                       
1EAC  1283          bcf    STATUS,RP0                       
1EAD  1486          bsf    PORTB,0x1                       
1EAE  2EAF          goto   0x06AF                         
1EAF  2EB0          goto   0x06B0                         
1EB0  1086          bcf    PORTB,0x1                       
1EB1  1683          bsf    STATUS,RP0                       
1EB2  1406          bsf    PORTB,0x0                       
1EB3  1283          bcf    STATUS,RP0                       
1EB4  3400          retlw 0x00
1EB5  1486          bsf    PORTB,0x1                       
1EB6  2EB7          goto   0x06B7                         
1EB7  2EB8          goto   0x06B8                         
1EB8  1086          bcf    PORTB,0x1                       
1EB9  2EFC          goto   0x06FC                         
1EBA  14F0          bsf    0x70,0x1                      
1EBB  082A          movf   0x2A,W                        
1EBC  0543          andwf  0x43,W                        
1EBD  1903          btfsc  STATUS,Z                       
1EBE  26D7          call   0x06D7                         
1EBF  0823          movf   0x23,W                        
1EC0  2716          call   0x0716                         
1EC1  18BC          btfsc  0x3C,0x1                      
1EC2  2EC9          goto   0x06C9                         
1EC3  0824          movf   0x24,W                        
1EC4  2716          call   0x0716                         
1EC5  092A          comf   0x2A,W                        
1EC6  0543          andwf  0x43,W                        
1EC7  1D03          btfss  STATUS,Z                       
1EC8  3400          retlw 0x00
1EC9  26FC          call   0x06FC                         
1ECA  083B          movf   0x3B,W                        
1ECB  00F8          movwf  0x78                          
1ECC  205F          call   0x005F                          
1ECD  26F2          call   0x06F2                         
1ECE  30A6          movlw  0xA6                          
1ECF  2705          call   0x0705                         
1ED0  26FC          call   0x06FC                         
1ED1  1C03          btfss  STATUS,C                       
1ED2  3400          retlw 0x00
1ED3  0BF8          decfsz 0x78,f                          
1ED4  2ECC          goto   0x06CC                         
1ED5  10F0          bcf    0x70,0x1                      
1ED6  3400          retlw 0x00
1ED7  26F2          call   0x06F2                         
1ED8  30A6          movlw  0xA6                          
1ED9  182C          btfsc  0x2C,0x0                      
1EDA  3808          iorlw  0x08                           
1EDB  2705          call   0x0705                         
1EDC  1803          btfsc  STATUS,C                       
1EDD  3400          retlw 0x00
1EDE  1C3C          btfss  0x3C,0x0                      
1EDF  2EE9          goto   0x06E9                         
1EE0  082C          movf   0x2C,W                        
1EE1  3906          andlw  0x06                           
1EE2  1ABC          btfsc  0x3C,0x5                      
1EE3  3838          iorlw  0x38                          
1EE4  1BAB          btfsc  0x2B,0x7                      
1EE5  3801          iorlw  0x01                           
1EE6  2705          call   0x0705                         
1EE7  1803          btfsc  STATUS,C                       
1EE8  3400          retlw 0x00
1EE9  0D2A          rlf    0x2A,W                        
1EEA  0D2B          rlf    0x2B,W                        
1EEB  2705          call   0x0705                         
1EEC  1803          btfsc  STATUS,C                       
1EED  3400          retlw 0x00
1EEE  1A3C          btfsc  0x3C,0x4                      
1EEF  1403          bsf    STATUS,C                       
1EF0  0D2A          rlf    0x2A,W                        
1EF1  2F05          goto   0x0705                         
1EF2  1683          bsf    STATUS,RP0                       
1EF3  1406          bsf    PORTB,0x0                       
1EF4  1283          bcf    STATUS,RP0                       
1EF5  1486          bsf    PORTB,0x1                       
1EF6  1006          bcf    PORTB,0x0                       
1EF7  1683          bsf    STATUS,RP0                       
1EF8  1006          bcf    PORTB,0x0                       
1EF9  1283          bcf    STATUS,RP0                       
1EFA  1086          bcf    PORTB,0x1                       
1EFB  3400          retlw 0x00
1EFC  1006          bcf    PORTB,0x0                       
1EFD  1683          bsf    STATUS,RP0                       
1EFE  1006          bcf    PORTB,0x0                       
1EFF  1283          bcf    STATUS,RP0                       
1F00  1486          bsf    PORTB,0x1                       
1F01  1683          bsf    STATUS,RP0                       
1F02  1406          bsf    PORTB,0x0                       
1F03  1283          bcf    STATUS,RP0                       
1F04  3400          retlw 0x00
1F05  00B2          movwf  0x32                          
1F06  3008          movlw  0x08                           
1F07  00B3          movwf  0x33                          
1F08  0DB2          rlf    0x32,f                          
1F09  1006          bcf    PORTB,0x0                       
1F0A  1683          bsf    STATUS,RP0                       
1F0B  1006          bcf    PORTB,0x0                       
1F0C  1803          btfsc  STATUS,C                       
1F0D  1406          bsf    PORTB,0x0                       
1F0E  1283          bcf    STATUS,RP0                       
1F0F  1486          bsf    PORTB,0x1                       
1F10  2F11          goto   0x0711                         
1F11  2F12          goto   0x0712                         
1F12  1086          bcf    PORTB,0x1                       
1F13  0BB3          decfsz 0x33,f                          
1F14  2F08          goto   0x0708                         
1F15  2F26          goto   0x0726                         
1F16  00B2          movwf  0x32                          
1F17  3008          movlw  0x08                           
1F18  00B3          movwf  0x33                          
1F19  0CB2          rrf    0x32,f                          
1F1A  1006          bcf    PORTB,0x0                       
1F1B  1683          bsf    STATUS,RP0                       
1F1C  1006          bcf    PORTB,0x0                       
1F1D  1803          btfsc  STATUS,C                       
1F1E  1406          bsf    PORTB,0x0                       
1F1F  1283          bcf    STATUS,RP0                       
1F20  1486          bsf    PORTB,0x1                       
1F21  2F22          goto   0x0722                         
1F22  2F23          goto   0x0723                         
1F23  1086          bcf    PORTB,0x1                       
1F24  0BB3          decfsz 0x33,f                          
1F25  2F19          goto   0x0719                         
1F26  1683          bsf    STATUS,RP0                       
1F27  1406          bsf    PORTB,0x0                       
1F28  1283          bcf    STATUS,RP0                       
1F29  1486          bsf    PORTB,0x1                       
1F2A  1003          bcf    STATUS,C                       
1F2B  1806          btfsc  PORTB,0x0                       
1F2C  1403          bsf    STATUS,C                       
1F2D  1086          bcf    PORTB,0x1                       
1F2E  3400          retlw 0x00
1F2F  3008          movlw  0x08                           
1F30  00B3          movwf  0x33                          
1F31  1486          bsf    PORTB,0x1                       
1F32  1003          bcf    STATUS,C                       
1F33  1806          btfsc  PORTB,0x0                       
1F34  1403          bsf    STATUS,C                       
1F35  1086          bcf    PORTB,0x1                       
1F36  0CB2          rrf    0x32,f                          
1F37  0BB3          decfsz 0x33,f                          
1F38  2F31          goto   0x0731                         
1F39  3400          retlw 0x00
1F3A  3FFF          addlw  0xff                          
1F3B  3FFF          addlw  0xff                          
1F3C  3FFF          addlw  0xff                          
1F3D  3FFF          addlw  0xff                          
1F3E  3FFF          addlw  0xff                          
1F3F  3FFF          addlw  0xff                          
1F40  3FFF          addlw  0xff                          
1F41  3FFF          addlw  0xff                          
1F42  3FFF          addlw  0xff                          
1F43  3FFF          addlw  0xff                          
1F44  3FFF          addlw  0xff                          
1F45  3FFF          addlw  0xff                          
1F46  3FFF          addlw  0xff                          
1F47  3FFF          addlw  0xff                          
1F48  3FFF          addlw  0xff                          
1F49  3FFF          addlw  0xff                          
1F4A  3FFF          addlw  0xff                          
1F4B  3FFF          addlw  0xff                          
1F4C  3FFF          addlw  0xff                          
1F4D  3FFF          addlw  0xff                          
1F4E  3FFF          addlw  0xff                          
1F4F  3FFF          addlw  0xff                          
1F50  3FFF          addlw  0xff                          
1F51  3FFF          addlw  0xff                          
1F52  3FFF          addlw  0xff                          
1F53  3FFF          addlw  0xff                          
1F54  3FFF          addlw  0xff                          
1F55  3FFF          addlw  0xff                          
1F56  3FFF          addlw  0xff                          
1F57  3FFF          addlw  0xff                          
1F58  3FFF          addlw  0xff                          
1F59  3FFF          addlw  0xff                          
1F5A  3FFF          addlw  0xff                          
1F5B  3FFF          addlw  0xff                          
1F5C  3FFF          addlw  0xff                          
1F5D  3FFF          addlw  0xff                          
1F5E  3FFF          addlw  0xff                          
1F5F  3FFF          addlw  0xff                          
1F60  3FFF          addlw  0xff                          
1F61  3FFF          addlw  0xff                          
1F62  3FFF          addlw  0xff                          
1F63  3FFF          addlw  0xff                          
1F64  3FFF          addlw  0xff                          
1F65  3FFF          addlw  0xff                          
1F66  3FFF          addlw  0xff                          
1F67  3FFF          addlw  0xff                          
1F68  3FFF          addlw  0xff                          
1F69  3FFF          addlw  0xff                          
1F6A  3FFF          addlw  0xff                          
1F6B  3FFF          addlw  0xff                          
1F6C  3FFF          addlw  0xff                          
1F6D  3FFF          addlw  0xff                          
1F6E  3FFF          addlw  0xff                          
1F6F  3FFF          addlw  0xff                          
1F70  3FFF          addlw  0xff                          
1F71  3FFF          addlw  0xff                          
1F72  3FFF          addlw  0xff                          
1F73  3FFF          addlw  0xff                          
1F74  3FFF          addlw  0xff                          
1F75  3FFF          addlw  0xff                          
1F76  3FFF          addlw  0xff                          
1F77  3FFF          addlw  0xff                          
1F78  3FFF          addlw  0xff                          
1F79  3FFF          addlw  0xff                          
1F7A  3FFF          addlw  0xff                          
1F7B  3FFF          addlw  0xff                          
1F7C  3FFF          addlw  0xff                          
1F7D  3FFF          addlw  0xff                          
1F7E  3FFF          addlw  0xff                          
1F7F  3FFF          addlw  0xff                          
1F80  3FFF          addlw  0xff                          
1F81  3FFF          addlw  0xff                          
1F82  3FFF          addlw  0xff                          
1F83  3FFF          addlw  0xff                          
1F84  3FFF          addlw  0xff                          
1F85  3FFF          addlw  0xff                          
1F86  3FFF          addlw  0xff                          
1F87  3FFF          addlw  0xff                          
1F88  3FFF          addlw  0xff                          
1F89  3FFF          addlw  0xff                          
1F8A  3FFF          addlw  0xff                          
1F8B  3FFF          addlw  0xff                          
1F8C  3FFF          addlw  0xff                          
1F8D  3FFF          addlw  0xff                          
1F8E  3FFF          addlw  0xff                          
1F8F  3FFF          addlw  0xff                          
1F90  3FFF          addlw  0xff                          
1F91  3FFF          addlw  0xff                          
1F92  3FFF          addlw  0xff                          
1F93  3FFF          addlw  0xff                          
1F94  3FFF          addlw  0xff                          
1F95  3FFF          addlw  0xff                          
1F96  3FFF          addlw  0xff                          
1F97  3FFF          addlw  0xff                          
1F98  3FFF          addlw  0xff                          
1F99  3FFF          addlw  0xff                          
1F9A  3FFF          addlw  0xff                          
1F9B  3FFF          addlw  0xff                          
1F9C  3FFF          addlw  0xff                          
1F9D  3FFF          addlw  0xff                          
1F9E  3FFF          addlw  0xff                          
1F9F  3FFF          addlw  0xff                          
1FA0  3FFF          addlw  0xff                          
1FA1  3FFF          addlw  0xff                          
1FA2  3FFF          addlw  0xff                          
1FA3  3FFF          addlw  0xff                          
1FA4  3FFF          addlw  0xff                          
1FA5  3FFF          addlw  0xff                          
1FA6  3FFF          addlw  0xff                          
1FA7  3FFF          addlw  0xff                          
1FA8  3FFF          addlw  0xff                          
1FA9  3FFF          addlw  0xff                          
1FAA  3FFF          addlw  0xff                          
1FAB  3FFF          addlw  0xff                          
1FAC  3FFF          addlw  0xff                          
1FAD  3FFF          addlw  0xff                          
1FAE  3FFF          addlw  0xff                          
1FAF  3FFF          addlw  0xff                          
1FB0  3FFF          addlw  0xff                          
1FB1  3FFF          addlw  0xff                          
1FB2  3FFF          addlw  0xff                          
1FB3  3FFF          addlw  0xff                          
1FB4  3FFF          addlw  0xff                          
1FB5  3FFF          addlw  0xff                          
1FB6  3FFF          addlw  0xff                          
1FB7  3FFF          addlw  0xff                          
1FB8  3FFF          addlw  0xff                          
1FB9  3FFF          addlw  0xff                          
1FBA  3FFF          addlw  0xff                          
1FBB  3FFF          addlw  0xff                          
1FBC  0782          addwf  PCL,f
1FBD  3440          retlw  0x40                          
1FBE  3441          retlw  0x41                          
1FBF  3442          retlw  0x42                          
1FC0  3442          retlw  0x42                          
1FC1  3443          retlw  0x43                          
1FC2  3443          retlw  0x43                          
1FC3  3444          retlw  0x44                          
1FC4  3444          retlw  0x44                          
1FC5  34C6          retlw  0xC6                          
1FC6  34C8          retlw  0xC8                          
1FC7  34C5          retlw  0xC5                          
1FC8  3445          retlw  0x45                          
1FC9  3446          retlw  0x46                          
1FCA  3446          retlw  0x46                          
1FCB  3447          retlw  0x47                          
1FCC  3402          retlw  0x02                           
1FCD  3403          retlw  0x03                           
1FCE  3404          retlw  0x04                           
1FCF  3448          retlw  0x48                          
1FD0  3448          retlw  0x48                          
1FD1  3405          retlw  0x05                           
1FD2  34C7          retlw  0xC7                          
1FD3  3484          retlw  0x84                          
1FD4  3485          retlw  0x85                          
1FD5  34C0          retlw  0xC0                          
1FD6  34C1          retlw  0xC1                          
1FD7  3480          retlw  0x80                          
1FD8  3482          retlw  0x82                          
1FD9  3481          retlw  0x81                          
1FDA  3483          retlw  0x83                          
1FDB  3449          retlw  0x49                          
1FDC  3489          retlw  0x89                          
1FDD  34C2          retlw  0xC2                          
1FDE  3406          retlw  0x06                           
1FDF  3488          retlw  0x88                          
1FE0  3487          retlw  0x87                          
1FE1  3486          retlw  0x86                          
1FE2  34C3          retlw  0xC3                          
1FE3  34C4          retlw  0xC4                          
1FE4  34C9          retlw  0xC9                          
1FE5  34CA          retlw  0xCA                          
1FE6  34CB          retlw  0xCB                          
1FE7  34C0          retlw  0xC0                          
1FE8  34CC          retlw  0xCC                          
1FE9  34C0          retlw  0xC0                          
1FEA  34C0          retlw  0xC0                          
1FEB  34C0          retlw  0xC0                          
1FEC  34C0          retlw  0xC0                          
1FED  34C0          retlw  0xC0                          
1FEE  34C0          retlw  0xC0                          
1FEF  34C0          retlw  0xC0                          
1FF0  34C0          retlw  0xC0                          
1FF1  34C0          retlw  0xC0                          
1FF2  34C0          retlw  0xC0                          
1FF3  34C0          retlw  0xC0                          
1FF4  34C0          retlw  0xC0                          
1FF5  34C0          retlw  0xC0                          
1FF6  34C0          retlw  0xC0                          
1FF7  34C0          retlw  0xC0                          
1FF8  34C0          retlw  0xC0                          
1FF9  34C0          retlw  0xC0                          
1FFA  34C0          retlw  0xC0                          
1FFB  34C0          retlw  0xC0                          
1FFC  3401          retlw  0x01                           
1FFD  3426          retlw  0x26                          
1FFE  3455          retlw  0x55                          
1FFF  3FFF          addlw  0xff                          
