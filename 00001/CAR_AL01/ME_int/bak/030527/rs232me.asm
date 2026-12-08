; SAMPLE
; Software communication Routines:
; 2003-0522

; 19200
;#define CLOCK	D'4000000'

; InitSerialMe
; GetByteFromME (needed GetByteFromME_Init before that) - for functionality with 4MHz oscillator
; M_GetChar (same as GetByteFromME_Init+GetByteFromME)
; M_SendChar

; used RAM locations
#if 0
TempChar		EQU	BASERAM+0x01
RX_TempChar		EQU	BASERAM+0x02
temp			EQU	BASERAM+0x03
TimeoutG		EQU	BASERAM+0x04
TimeoutH		EQU	BASERAM+0x05
TimeoutL		EQU	BASERAM+0x06
#endif

;--------------------------------------------------------------------
; For communication routines

#define 		PARITY_ME	0

#if 1
; ME
#define			MRX_PORT	PORTB
#define			_MRX_BIT	_MRX
#define			MTX_PORT	PORTB
#define			MTX_PORT_MEM	RAMportB
#define			_MTX_BIT	_MTX
#else
; Terminal (for testing)
#define			MRX_PORT	PORTA
#define			_MRX_BIT	_TRX
#define			MTX_PORT	PORTA
#define			MTX_PORT_MEM	RAMportA
#define			_MTX_BIT	_TTX
#endif

; 1 is for ME equipment
#define 		M_TX_INVERTED	0
#define 		M_RX_INVERTED	0

;--------------------------------------------------------------------
GetByteFromME_Init:
			MOVWF	temp
; Set timeout value
			MOVLW	_ME_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ME_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ME_Timeout
			MOVWF	TimeoutL

			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
M_GetChar:
; Set timeout value
			MOVLW	_ME_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ME_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ME_Timeout
			MOVWF	TimeoutL
;--------------------------------------------------------------------
; Get current byte from ME
; Z=1 if timeout
#if CLOCK==D'9216000'
_ME_Timeout		EQU	0x6040	; about 100ms
#endif
#if CLOCK==D'4000000'
_ME_Timeout		EQU	0x3020*4	; about 100ms
#endif
_ME_TimeoutG		EQU	0x00
GetByteFromME:
;
GetByteFromME01:
; check for presense of START pulse
#if M_RX_INVERTED
			BTFSC	MRX_PORT,_MRX_BIT
#else
			BTFSS	MRX_PORT,_MRX_BIT
#endif
			GOTO	M_GetChar_
; still no data from the phone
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
			RETURN
#if 0
;--------------------------------------------------------------------
CheckRX_StatusME:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			BSF	STATUS,Z
#if M_RX_INVERTED
			BTFSC	MRX_PORT,_MRX_BIT
#else
			BTFSS	MRX_PORT,_MRX_BIT
#endif
			BCF	STATUS,Z
			RETURN
#endif
;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; 
M_GetChar_:
#if PARITY_ME
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_DelayM
; check RX line
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			GOTO	M_RX_Error_
			CALL	RS232_Delay2Rm
; Get 8 bits
; 0
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2Rm
; 1
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2Rm
; 2
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2Rm
; 3
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2Rm
; 4
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2Rm
; 5
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2Rm
; 6
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2Rm
; 7
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2Rm

#if PARITY_ME
#if M_RX_INVERTED
			BTFSS	MRX_PORT,_MRX_BIT
#else
			BTFSC	MRX_PORT,_MRX_BIT
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2Rm
#endif
; Check Stop bit - should be always 1
#if M_RX_INVERTED
			BTFSC	MRX_PORT,_MRX_BIT
#else
			BTFSS	MRX_PORT,_MRX_BIT
#endif
			GOTO	M_RX_Error_

#if PARITY_ME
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
			GOTO	M_RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			RETURN
M_RX_Error_:
			RETLW	0x00

;--------------------------------------------------------------------
RS232_DelayM:	; h-6 commands here (incl. CALL)
#if CLOCK==D'9216000'
; half period == 60 commands
			MOVLW	.4
			MOVWF	temp
RS232_Delay01m:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01m	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
#else
#if CLOCK==D'4000000'
; half period ~= 26.04 commands
			MOVLW	.2
			MOVWF	temp
RS232_Delay01m:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01m	;
			NOP		;
#else
	Error "Different Clock Speed"
#endif
#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2Rm:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	RS232_Delay2m
;--------------------------------------------------------------------
RS232_Delay2Tm:
RS232_Delay2m:		; p-10 commands here
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS232_Delay2_01m:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01m	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
#else
#if CLOCK==D'4000000'
; period == 52 commands
			MOVLW	.3
			MOVWF	temp
RS232_Delay2_01m:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01m	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
#else
	Error "Different Clock Speed"
#endif
#endif
			RETURN


; Controller to PC terminal communications
;--------------------------------------------------------------------
; send char to serial port
M_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY_ME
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
			CALL	M_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	M_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	M_TX_Out_
#if PARITY_ME
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	M_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	M_TX_Out_
#if 0
; to avoid false alarms when send several chars in sequence
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	M_TX_Out_
#endif
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
M_TX_Out_:
			BCF	MTX_PORT_MEM,_MTX_BIT
#if M_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			BSF	MTX_PORT_MEM,_MTX_BIT
			MOVF	MTX_PORT_MEM,w
			MOVWF	MTX_PORT
			NOP
			GOTO	RS232_Delay2m

;--------------------------------------------------------------------
InitSerialMe:
#if T_TX_INVERTED
			MOVLW	(1<<_MTX)^0xFF
			ANDWF	MTX_PORT_MEM,f
#else
			MOVLW	1<<_MTX
			IORWF	MTX_PORT_MEM,f
#endif
			MOVWF	MTX_PORT
			RETURN

