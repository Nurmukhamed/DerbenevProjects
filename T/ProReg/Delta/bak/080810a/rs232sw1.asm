; SAMPLE
; supported values: D'4000000', D'7372800', D'9216000'
;#define CLOCK D'9216000'

#define	_BAUD_RATE	D'57600'
; supported values: 9600, 57600 (only for 7372800)

; Software communication Routines:
; 2003-0726

#define _NEXT_CMD_REL	1	; length of GOTO instruction for PIC16

; which part of code to use
#define SERIAL_RX	1
#define SERIAL_TX	0

; InitSerial
; T_GetByteFromTerm
; T_GetChar
; T_SendChar
; CheckT_RX_Status

; used RAM locations
#if 0
TempChar		EQU	BASERAM+0x01
RX_TempChar		EQU	BASERAM+0x02
temp			EQU	BASERAM+0x03
TimeoutG		EQU	BASERAM+0x04
TimeoutH		EQU	BASERAM+0x05
TimeoutL		EQU	BASERAM+0x06
TTX_DataPointerH	EQU	BASERAM+0x06
TTX_DataPointerL	EQU	BASERAM+0x07
TTX_DataCounterH	EQU	BASERAM+0x08
TTX_DataCounterL	EQU	BASERAM+0x09
#endif

;--------------------------------------------------------------------
; For communication routines

#define 		PARITY	0

#if SERIAL_RX
#define			RX_PORT		PORTB
#define			_RX_BIT		0
#endif

;#if SERIAL_TX
;#define			TX_PORT		PORTA
;#define			TX_PORT_MEM	RAMportA
;#define			_TX_BIT		1
;#endif

; 0 is for MAX232
#define 		T_TX_INVERTED	0
#define 		T_RX_INVERTED	0

#if SERIAL_RX
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
_Timeout		EQU	0xCC80	; about 20sec @ 4MHz resonator
_TimeoutG		EQU	0x05 ;0x12	;
GetByteFromTerm:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromTerm01:
			CALL	CheckT_RX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromTerm02	; still no data
			GOTO	GetByteFromTerm03
GetByteFromTerm02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromTerm01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromTerm01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromTerm01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromTermFin
GetByteFromTerm03:
; get phone data
			GOTO	T_GetChar_
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromTermFin
GetByteFromTermFin:
			RETURN

;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			BSF	STATUS,Z
#if T_RX_INVERTED
			BTFSC	RX_PORT,_RX_BIT
#else
			BTFSS	RX_PORT,_RX_BIT
#endif
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; 
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			CLRWDT				; if needed
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	RX_PORT,_RX_BIT
#else
			BTFSS	RX_PORT,_RX_BIT
#endif
			GOTO	T_RX_Error_

#if PARITY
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
			GOTO	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN
;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	RS232_Delay2
#endif

;--------------------------------------------------------------------
RS232_Delay:	; h-6 commands here (incl. CALL)
#if CLOCK==D'9216000'
#if _BAUD_RATE==D'9600'
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS232_Delay01:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL

			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'57600'
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
	Error "Different Clock Speed"
#endif
#endif
#else
#if CLOCK==D'7372800'
#if _BAUD_RATE==D'9600'

; half period = 96 commands
			MOVLW	.8
			MOVWF	temp
RS232_Delay01:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'57600'
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
	ERROR	"unsupported BAUD_RATE"
#endif
#endif
#else
#if CLOCK==D'4000000'
; half period ~= 52 commands
			MOVLW	.4
			MOVWF	temp
RS232_Delay01:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;
#else
	Error "Different Clock Speed"
#endif
#endif
#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2T:
RS232_Delay2:		; p-10 commands here
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; period == 240 commands
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
#if CLOCK==D'7372800'
#if _BAUD_RATE==D'9600'
; period == 192 commands
			MOVLW	.17
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'57600'
; period=32
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
	ERROR	"unsupported BAUD_RATE"
#endif
#endif
#else
#if CLOCK==D'4000000'
; period == 102 commands
			MOVLW	.8
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
			GOTO	$+_NEXT_CMD_REL
#else
	Error "Different Clock Speed"
#endif
#endif
#endif
			RETURN

#if SERIAL_TX
; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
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
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_
#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; to avoid false alarms when send several chars in sequence
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
			BCF	TX_PORT_MEM,_TX_BIT
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			BSF	TX_PORT_MEM,_TX_BIT
			MOVF	TX_PORT_MEM,w
			MOVWF	TX_PORT
			NOP
			GOTO	RS232_Delay2T
#endif

;--------------------------------------------------------------------
InitSerial:
#if SERIAL_TX
#if T_TX_INVERTED
			MOVLW	(1<<_TX_BIT)^0xFF
			ANDWF	TX_PORT_MEM,f
#else
			MOVLW	1<<_TX_BIT
			IORWF	TX_PORT_MEM,f
#endif
			MOVWF	TX_PORT
#endif

; init variables
			RETURN

