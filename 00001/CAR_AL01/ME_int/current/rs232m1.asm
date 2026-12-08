;--------------------------------------------------------------------
; Get current byte from the ME
; Z=1 if timeout
_ME_Timeout		EQU	0x3020*2	; 100ms ?
_ME_TimeoutG		EQU	0x00	;
GetByteFromME:
; Set timeout value
			MOVLW	_ME_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ME_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ME_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CALL	CheckME_RX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the phone
			GOTO	GetByteFromME03
GetByteFromME02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromMEFin
GetByteFromME03:
; get phone data
			GOTO	GetChar_
GetByteFromMEFin:
			RETURN

;--------------------------------------------------------------------
CheckME_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSS	PORTB,_MRX	;^
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
M_RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
M_RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	M_RS232_Delay01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
M_RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
M_RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22
			MOVWF	temp
M_RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	M_RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
; Controller to ME communications
; get character from serial port
; RX1 pin on PORTB
; Do not make a CALL to here
;GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
GetChar_:
;			BSF	Flag,_Parity
			CLRF	RX_TempChar
			CALL	M_RS232_DelayS
; check RX line
			BTFSS	PORTB,_MRX	;^
			GOTO	RX_Error_
			CALL	M_RS232_Delay2Rs
; Get 8 bits
; 0
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,0
			CALL	M_RS232_Delay2Rs
; 1
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,1
			CALL	M_RS232_Delay2Rs
; 2
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,2
			CALL	M_RS232_Delay2Rs
; 3
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,3
			CALL	M_RS232_Delay2Rs
; 4
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,4
			CALL	M_RS232_Delay2Rs
; 5
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,5
			CALL	M_RS232_Delay2Rs
; 6
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,6
			CALL	M_RS232_Delay2Rs
; 7
			BTFSS	PORTB,_MRX	;^
			BSF	RX_TempChar,7
			CALL	M_RS232_Delay2Rs

#if 0
; for parity bit
			BTFSS	PORTB,_MRX	;^
			BCF	Flag,_Parity
			CALL	M_RS232_Delay2Rs
#endif
; Check Stop bit - should be always 1
			BTFSC	PORTB,_MRX	;^
			GOTO	RX_Error_

#if 0
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	RX_Error_
; do nothing
			CLRF	TempChar
			GOTO	GetCharRet_
#endif
RX_Error_:
			CLRF	RX_TempChar
			GOTO	GetCharRet_
GetCharRet_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
M_RS232_DelayS:	; 54 commands here (incl. CALL)
;#if !DEBUG
; half period == 60 commands
			MOVLW	.4
			MOVWF	temp
M_RS232_Delay01s:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	M_RS232_Delay01s	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
M_RS232_Delay2Rs:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
M_RS232_Delay2s:
; delay full period of required frequency
; for 9.216MHz resonator and 19200 bits/sec
; 1 command=.434027778 mks
; Period T= 120 commands
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 120 commands ; 110 here (including CALL)
			MOVLW	.10
			MOVWF	temp
M_RS232_Delay2s_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	M_RS232_Delay2s_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
; Controller to ME communications
; send char to serial port
M_SendChar:
; software implemented serial communications
			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if 0
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	TX_Out_
#if 0
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	TX_Out_
#endif

; Send 'Stop' bit
			CLRW
			ADDLW	0x01
			CALL	TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
TX_Out_:
			BTFSC	STATUS,Z	;^
			GOTO	TX_OUT01_
			NOP
			BCF	RAMportB,_MTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	M_RS232_Delay2s
TX_OUT01_:		
			BSF	RAMportB,_MTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	M_RS232_Delay2s

