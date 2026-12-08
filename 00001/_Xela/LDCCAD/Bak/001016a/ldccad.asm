; Date: 15-Oct-2000 Rev. A
;
;--------- Project 'LDCCAD - Long-Distance Calls Code Access Device' -------
; Telephone: 
; F=32KHz
; 1 command=.125 ms

TRUE	equ	1
FALSE	equ	0

; PIC 12C508A (fully functional version) or 16F84 (test version)

#define 	PIC16F84	1
#define 	DEBUG		0
#define 	DEBUG508	0
#define EEPROM	1


			TITLE	"Project"

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _LP_OSC
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_ON & _LP_OSC
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"


			ORG	0000h

; goto aa
			GOTO	PowerUp		; 0000
#if PIC16F84

			ORG	0005h
#endif
;--------------------------------------------------------------------
; Generate tone 250ms
Beep:
			MOVLW	.255
			MOVWF	DelayValue
#if PIC16F84
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	temp
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w

Beep1:
			BTFSS	Flag,_BeepTone
			GOTO	Beep1a
			GOTO	$+1
			GOTO	$+1
Beep1a:
			MOVF	temp,w
			MOVWF	PORTB
			NOP
			GOTO	$+1

			BTFSS	Flag,_BeepTone
			GOTO	Beep1b
			GOTO	$+1
			GOTO	$+1
Beep1b:
			MOVF	RAMportB,w
			MOVWF	PORTB

#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	temp
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w

Beep1:
			MOVF	temp,w
			MOVWF	GPIO

			NOP
			GOTO	$+1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			DECFSZ	DelayValue,f
			GOTO	Beep1

			RETLW	0x00


;--------------------------------------------------------------------
SetDigitTimeout:
			MOVLW	HIGH	_Timeout_1
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout_1
			MOVWF	TimeoutL
			RETLW	0x00

;--------------------------------------------------------------------
SetNumberTimeout:
			MOVLW	HIGH	_Timeout_5
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout_5
			MOVWF	TimeoutL
			RETLW	0x00
;--------------------------------------------------------------------
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
Timeout:
			RETLW	0x00
TE_Exit:
			RETLW	0x01			; Timeout hasn't been reached

;--------------------------------------------------------------------
PowerUp:
;			GOTO	PowerOnInit
;--------------------------------------------------------------------
PowerOnInit:
#if !PIC16F84
			MOVLW	(1<<NOT_GPWU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0) ; |(1<<NOT_GPPU)|(1<<T0CS)|(1<<T0SE)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			OPTION
			MOVLW	_TRIS1
			TRIS	GPIO
#else
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA		; Set data direction for Port_A
			MOVLW	_Init_B1
			MOVWF	PORTB		; Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0
			CLRF	RAMportB

			MOVLW	0x00		; disable all interrupts
			MOVWF	INTCON
#endif
; initialize variables
#if PIC16F84
			CLRF	RAMportB
			CLRF	PORTB
			CLRF	PORTA
#else
			CLRF	RAM_GPIO
#endif
;			GOTO	Start1
;Start1:
; some delay (appx 1 second) to ensure the power
#if !DEBUG508
			MOVLW	.16
			MOVWF	DelayValue
Pwrup:
			CALL	Delay60ms
			DECFSZ	DelayValue,f
			GOTO	Pwrup
#endif
;--------------------------------------------------------------------
			CALL	EEPROM_Read
; check code validity
			MOVLW	CodeArea
			MOVWF	FSR
; if first digit of the code is 0x00 then disable calls permanently (no code was entered)
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	DisableAll

; if all 'FF' (no EEPROM) then disable calls permanently
			MOVLW	_CodeLength
			MOVWF	temp
ChkVal01:
			MOVLW	0xFF
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	ChkVal02
; current code is 0xFF
; check the next
			INCF	FSR,f
			DECFSZ	temp,f
			GOTO	ChkVal01
; all codes are 0xFF - disable all calls
DisableAll:
			BSF	Flag,_PermanentBlockDialing
			GOTO	Init
ChkVal02:
; at least one code is not 0xFF
			BCF	Flag,_PermanentBlockDialing
			GOTO	Init

;--------------------------------------------------------------------
Reset:
			CLRWDT
			CALL	Beep
			BSF	Flag,_EnterCodeMode
			GOTO	Init01
;--------------------------------------------------------------------
Init:
			CLRWDT
#if 0
; for testing only
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	TestCode0
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode1
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode2
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode3
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode4
			MOVWF	INDF
#endif
			GOTO	Init00

;****************************************************************
;       Byte Write Routine
;*****************************************************************
;
EEPROM_Write:
		MOVLW	BufCodeArea	; set beginning memory address to FSR
		MOVWF	FSR
        
		movlw	_CodeLength	; set number of bytes to write
		movwf	bcount		;
		clrf	addr		; set starting address to 00 
byte:		call    BSTART		; generate start bit
		MOVLW	b'10100000'	; move slave address
		movwf	txbuf		; into transmit buffer

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	TX		; and send it        

		movf	addr,w		; move word address
		movwf	txbuf		; into transmit buffer

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	TX		; and send it        

		MOVF	INDF,w		; get RAM data
		INCF	FSR,f
		movwf	txbuf		; to tranmit buffer

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	TX		; and transmit it
		call	BSTOP		; generate stop bit

;		CALL	Delay10ms
;--------------------------------------------------------------------
;Delay10ms:
		MOVLW	.23
		MOVWF	temp	; 2
Delay10ms1:
		NOP	
		DECFSZ	temp,f
		GOTO	Delay10ms1	; 4
		CLRWDT
;		RETLW	0x00	; 4
; total delay (incl. CALL) =2+10*8=80x.125ms=10ms

		incf	addr,f		; add 1 to address counter
		decfsz	bcount,f	; all 8 bytes written?
		goto	byte		; no, do another byte

		RETLW	0x00

;--------------------------------------------------------------------
; Read Code From EEPROM
; current code is placed to RAM from CodeArea
#if EEPROM
;**************************************************************
;       READ (read routine)
;       This routine reads 8 consecutive addresses of the
;       serial EE device starting at address 00 in the
;       random access mode (non-sequential read). Reading 
;       the device using the random access mode
;       requires that the address pointer be set for every 
;       byte before the read takes place. The address pointer
;       is set by sending a 'write mode' control byte with the
;       address of the location to read.  
;***************************************************************
EEPROM_Read:
		MOVLW	CodeArea	; set beginning memory address to FSR
		MOVWF	FSR

		movlw	_CodeLength	; set number of bytes to read
		movwf	bcount		; 

		clrf	addr		; set starting address to 00 
rbyte:		call	BSTART		; generate start bit
					; now send the write control byte and
					; address to set the pointer
		movlw	b'10100000'	; get slave address (write mode)
		movwf	txbuf		; into transmit buffer

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	TX		; and send it        

		movf	addr,w		; get word address
		movwf	txbuf		; into transmit buffer

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	TX		; and send it
					; now read one byte from the part
		call	BSTART		; generate start bit
		movlw	b'10100001'	; get slave address and read mode
		movwf	txbuf		; into transmit buffer

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	TX		; and transmit it

			MOVLW	$+3
			MOVWF	RetAddr
			GOTO	RX		; read 1 byte from serial EE

		MOVF	datai,w		;*
	 	MOVWF	INDF		;* place data to RAM
		INCF	FSR,f		;*

		call	BSTOP		; send stop bit to end transmission
		incf	addr,f		; add 1 to address counter
		decfsz	bcount,f	; yes, are all 8 bytes read?
		goto	rbyte		; no, do another byte

		RETLW	0x00

;**************************************************************
;       Start Bit Subroutine
;       this routine generates a start bit
;       (Low going data line while clock is high)          
;**************************************************************
BSTART
#if PIC16F84
			BSF	PORTB,_SDA	; make sure data is high
			MOVLW	_Init_B1
			BSF	STATUS,RP0
			MOVWF	PORTB		; SCL and SDA for output
			BCF	STATUS,RP0

			BSF	PORTB,_SDA	; make sure data is high
			BCF	PORTB,_SCL	; make sure clock is low
			nop
			BSF	PORTB,_SCL	; set clock high
			nop
			BCF	PORTB,_SDA	; data line goes low during
						; high clock for start bit
			nop			; timing adjustment
			BCF	PORTB,_SCL	; start clock train

#else
			BSF     GPIO,_SDA   ; make sure data is high
			MOVLW	_TRIS1
			TRIS	GPIO

			BSF	GPIO,_SDA	; make sure data is high
			BCF	GPIO,_SCL	; make sure clock is low
			nop
			BSF	GPIO,_SCL	; set clock high
			nop
			BCF	GPIO,_SDA	; data line goes low during
						; high clock for start bit
			nop			; timing adjustment
			BCF	GPIO,_SCL	; start clock train
#endif
			RETLW	0x00

;************************************************************
;       Stop Bit Subroutine
;       This routine generates a stop bit
;       (High going data line while clock is high)
;************************************************************
BSTOP
#if PIC16F84
		BCF	PORTB,_SDA	; make sure data is low
		MOVLW	_Init_B1
		BSF	STATUS,RP0
		MOVWF	PORTB		; SCL and SDA for output
		BCF	STATUS,RP0

		BCF	PORTB,_SDA	; make sure data line is low
		nop
		BSF	PORTB,_SCL	; set clock high
		nop
		BSF	PORTB,_SDA	; data goes high while clock high
					; for stop bit
		nop
		BCF	PORTB,_SCL	; set clock low again
#else
		BCF	GPIO,_SDA	; make sure data is low
		MOVLW	_TRIS1
		TRIS	GPIO

		BCF	GPIO,_SDA	; make sure data line is low
		nop
		BSF	GPIO,_SCL	; set clock high
		nop
		BSF	GPIO,_SDA	; data goes high while clock high
					; for stop bit
		nop
		BCF	GPIO,_SCL	; set clock low again
#endif
		RETLW	0x00

;*************************************************************
;       BITOUT routine takes the bit of data in 'do' and
;       transmits it to the serial EE device
;*************************************************************
BITOUT
#if PIC16F84
		MOVLW	_Init_B1
		BSF	STATUS,RP0
		MOVWF	PORTB		; SCL and SDA for output
		BCF	STATUS,RP0

		BTFSS	eeprom,do	; check for state of data bit to xmit
		goto	bitlow		; low? go set data line low
		BSF	PORTB,_SDA	; high? set data line high
		goto	clkout		; go toggle the clock
#else
		MOVLW	_TRIS1
		TRIS	GPIO

		BTFSS	eeprom,do	; check for state of data bit to xmit
		goto	bitlow		; low? go set data line low
		BSF	GPIO,_SDA	; high? set data line high
		goto	clkout		; go toggle the clock
#endif
bitlow:
#if PIC16F84
		BCF	PORTB,_SDA	; output a low bit
#else
		BCF	GPIO,_SDA	; output a low bit
#endif
clkout:
#if PIC16F84
		BSF	PORTB,_SCL	; set clock line high
		nop
		BCF	PORTB,_SCL	; return clock line low
#else
		BSF	GPIO,_SCL	; set clock line high
		nop
		BCF	GPIO,_SCL	; return clock line low
#endif
		RETLW	0x00
                                                              
;**************************************************************
;       BITIN routine reads one bit of data from the 
;       serial EE device and stores it in the bit 'di'
;**************************************************************
BITIN
		BSF	eeprom,di	; assume input bit is high

#if PIC16F84
		MOVLW	_Init_B2	; make SDA an input line
		BSF	STATUS,RP0
		MOVWF	PORTB
		BCF	STATUS,RP0

		BSF	PORTB,_SDA	; set sdata line for input
		BSF	PORTB,_SCL	; set clock line high
		NOP			; just sit here a sec
		BTFSS	PORTB,_SDA	; read the data bit
		bcf     eeprom,di	; input bit was low, set 'di' accordingly
		BCF	PORTB,_SCL	; set clock line low
#else
		MOVLW	_TRIS2
		TRIS	GPIO

		BSF	GPIO,_SDA	; set sdata line for input
		BSF	GPIO,_SCL	; set clock line high
		NOP			; just sit here a sec
		BTFSS	GPIO,_SDA	; read the data bit
		bcf     eeprom,di	; input bit was low, set 'di' accordingly
		BCF	GPIO,_SCL	; set clock line low
#endif
		RETLW	0x00

;****************************************************************
;       Transmit Data Subroutine
;****************************************************************
TX
		movlw	0x08
		movwf	count		; set the #bits to 8
TXLP
		bcf	eeprom,do	; assume bit out is low
		btfsc   txbuf,0x7	; is bit out really low?
		bsf	eeprom,do	; no, set it high
		call	BITOUT		; send the bit to serial EE
		rlf	txbuf,f		; rotate txbuf left
		decfsz	count,f		; 8 bits done?
		goto	TXLP		; no - go again
		call	BITIN		; read ack bit

;		btfsc	eeprom,di	; check ack bit
;		GOTO	EEPROM_Error	; device did not pull data low

		MOVF	RetAddr,w
		MOVWF	PCL
;		RETLW	0x00
                    
;****************************************************************
;       Receive data routine
;       This routine reads one byte of data from the part
;       into the 'datai' register.  It then sends a high 
;       ack bit to indicate that no more data is to be read
;****************************************************************
RX
	        clrf	datai		; clear input buffer
	        movlw	0x08		; set # bits to 8
	        movwf   count
		bcf	STATUS,C	; make sure carry bit is low
RXLP		rlf	datai,f		; rotate datai 1 bit left
		call	BITIN		; read a bit
		btfsc	eeprom,di
		bsf	datai,0x0	; set bit 0 if necessary
		decfsz	count,f		; 8 bits done?
		goto	RXLP		; no, do another
		bsf	eeprom,do	; set ack bit = 1
		CALL	BITOUT		; to finish transmission

		MOVF	RetAddr,w
		MOVWF	PCL
;		RETLW	0x00
;    
;EEPROM_Error:
;		CALL	Beep
;		GOTO	EEPROM_Error

#endif		; EEPROM

;--------------------------------------------------------------------
Delay60ms:
		MOVLW	.47
		MOVWF	temp	; 2
Delay60ms1:
		GOTO	$+1	;
		GOTO	$+1	;
		GOTO	$+1	;
		CLRWDT
		DECFSZ	temp,f
		GOTO	Delay60ms1	; 10
		NOP
		GOTO	$+1
		GOTO	$+1
		RETLW	0x00	; 4
; total delay (incl. CALL) =2+10*47+4=480x.125ms=60ms

;--------------------------------------------------------------------
Init00:
#if 0
; for testing only
			MOVLW	CodeArea
			MOVWF	FSR
			MOVLW	TestCode0
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode1
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode2
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode3
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode4
			MOVWF	INDF
#endif

; clear code buffer
#if 0
;			CLRF	BufCodeArea+0
;			CLRF	BufCodeArea+1
;			CLRF	BufCodeArea+2
;			CLRF	BufCodeArea+3
;			CLRF	BufCodeArea+4
#else
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	_CodeLength
			MOVWF	temp
Init00a:		CLRF	INDF
			INCF	FSR,f
			DECFSZ	temp,f
			GOTO	Init00a
#endif


; set default parameters
			BCF	Flag,_EnterCodeMode
Init01:
; set default modes
			BCF	Flag,_CheckCode
			BCF	Flag,_BlockDialing
			BCF	Flag,_CodeBufferOverflow
			BCF	Flag,_BeepTone
; for detection 'empty' number (only code is entered)
			BCF	Flag,_NumberIsEmpty
; set timeout
			CALL	SetDigitTimeout
			CLRF	NumberOfDigitsEntered

;			GOTO	WaitingForReceiverUp
;--------------------------------------------------------------------
WaitingForReceiverUp:
			CLRWDT

#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForReceiverUpRet
; Receiver is UP - low voltage
			GOTO	WaitingForPulse
WaitingForReceiverUpRet:
; check 'RESET' button
#if PIC16F84
; reprogram PORTB to input
			MOVLW	_Init_B2
			BSF	STATUS,RP0
			MOVWF	PORTB		; SDA for input
			BCF	STATUS,RP0
			MOVF	PORTB,w
			MOVWF	temp
; reprogram PORTB back to output
			MOVLW	_Init_B1
			BSF	STATUS,RP0
			MOVWF	PORTB		; SDA for input
			BCF	STATUS,RP0
; check the button
			BTFSS	temp,_SDA
			GOTO	Reset
#else
; reprogram GPIO to input
			MOVLW	_TRIS2
			TRIS	GPIO		; SDA for input
			NOP
			MOVF	GPIO,w
			MOVWF	temp
; reprogram GPIO back to output
			MOVLW	_TRIS1
			TRIS	GPIO		; SDA for input
; check the button
			BTFSS	temp,_SDA
			GOTO	Reset
#endif
			GOTO	WaitingForReceiverUp
;--------------------------------------------------------------------
WaitingForPulse:
			CLRWDT
#if DEBUG
	MOVLW	0x01
	MOVWF	PORTA
#endif

#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForPulseRet
; if high voltage in the line

; clear current digit
			CLRF	Digit
;			CALL	ClearElapsedTime
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL

			CALL	SetDigitTimeout
			GOTO	GotUpperLevel
WaitingForPulseRet:
			GOTO	WaitingForPulse
;--------------------------------------------------------------------
GotUpperLevel:
			CLRWDT
#if DEBUG
	MOVLW	0x02
	MOVWF	PORTA
#endif
; while dialing a new code disable dialing it out to the line
			BTFSC	Flag,_EnterCodeMode
			BSF	Flag,_BlockDialing

			BTFSC	Flag,_PermanentBlockDialing
			BSF	Flag,_BlockDialing
; check blocking mode
			BTFSS	Flag,_BlockDialing
			GOTO	GotUpperLevel00c
; blocking mode is ON
#if PIC16F84
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
			CALL	Delay60ms
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			CALL	Delay60ms
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			GOTO	GotUpperLevel00c

GotUpperLevel00a:
; timing correction
			MOVLW	LOW	_Timeout_AddOn
			ADDWF	ElapsedTimeL,f
			BTFSC	STATUS,C
			INCF	ElapsedTimeH,f
			MOVLW	HIGH	_Timeout_AddOn
			ADDWF	ElapsedTimeH,f
;			GOTO	GotUpperLevel00c

GotUpperLevel00c:

			CALL	IncElapsedTime
#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
			GOTO	GotUpperLevel1
; if low voltage in the line
; Set timeout
			CALL	SetDigitTimeout
;			CALL	ClearElapsedTime
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			BSF	Flag,_CheckDigitTimeout

			BCF	Flag,_NumberIsEmpty
			INCF	Digit,f
			MOVLW	0x0A+1
			SUBWF	Digit,w
			BTFSS	STATUS,C
			GOTO	GotLowerLevel
; If > 10 pulses then error (too many pulses counted)
			GOTO	Init		; DigitOutOfRange
GotUpperLevel1:
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotUpperLevelRet
; In ElapsedTime>Timeout then we're here
; Hang up
GotUpperLevelHU:
			CALL	Fuck
			GOTO	Init
GotUpperLevelRet:
			GOTO	GotUpperLevel
;--------------------------------------------------------------------
GotLowerLevel:
			CLRWDT
#if DEBUG
	MOVLW	0x04
	MOVWF	PORTA
#endif
			CALL	IncElapsedTime

			BTFSS	Flag,_CheckDigitTimeout
			GOTO	GotLowerLevel2

			CALL	SetDigitTimeout
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotLowerLevel2

; If ElapsedTime > Digit_Timeout Value then we're here (Current digit is dialed)
			BCF	Flag,_CheckDigitTimeout

; If we are in 'Enter Code' mode then place the code to memory
			BTFSC	Flag,_EnterCodeMode
			GOTO	GLL01

; if code buffer is full then skip enable code checking and do not place current digit to memory
			BTFSC	Flag,_CodeBufferOverflow
			GOTO	GLL02

; If we are in 'Check Code' mode then place the code to memory, too
			BTFSC	Flag,_CheckCode
			GOTO	GLL01

; check if the first dialed digit is '8' then disable further dialing until the right code is entered
			MOVF	NumberOfDigitsEntered,f
			BTFSS	STATUS,Z
			GOTO	GLL01		; if it's not the first digit then ignore it
; check the digit value
			MOVLW	0x08
			SUBWF	Digit,w
			BTFSS	STATUS,Z
			GOTO	GLL01		; the current digit is not '8'
; enable code checking
			BSF	Flag,_CheckCode
; disable further dialing
			BSF	Flag,_BlockDialing
			GOTO	GLL02	; 
GLL01:
; placing current (dialed) digit to memory
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVF	NumberOfDigitsEntered,w
			ADDWF	FSR,f
			MOVF	Digit,w
			MOVWF	INDF		;(FSR):=Digit

			BTFSS	Flag,_CheckCode
			GOTO	SkipCodeChecking
; check for 'ENABLE' code
; by comparing RAM locations CodeArea and BufCodeArea
			MOVLW	0x00
			MOVWF	temp
ChkCode:
			MOVLW	BufCodeArea
			ADDWF	temp,w
			MOVWF	FSR

			MOVF	INDF,w
			MOVWF	temp1

			MOVLW	CodeArea
			ADDWF	temp,w
			MOVWF	FSR

			MOVF	INDF,w
			SUBWF	temp1,w
			BTFSS	STATUS,Z
			GOTO	DifferentCodes
; codes are the same
			INCF	temp,f
			MOVLW	_CodeLength
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ChkCode
; finished - both codes are THE SAME

;			GOTO	TheSameCodes

TheSameCodes:
			BSF	Flag,_NumberIsEmpty
; got the right code
; enable dialing
			BCF	Flag,_BlockDialing
; once the right code is entered do not check for it until the receiver is down
			BCF	Flag,_CheckCode
#if DEBUG
;			CALL	Beep
#endif
; finished - codes are different
DifferentCodes:
SkipCodeChecking:
			CLRF	Digit		; clear counter for a new digit
; Increment NumberOfDigitsEntered
; check for too many digits

			BTFSC	Flag,_CodeBufferOverflow
			GOTO	GLL02

			INCF	NumberOfDigitsEntered,f
			MOVLW	_MaxNumberOfDigits
			SUBWF	NumberOfDigitsEntered,w	;
			BTFSS	STATUS,C
			GOTO	GotLowerLevel2
; In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
			BSF	Flag,_CodeBufferOverflow
			GOTO	GotLowerLevelRet
GLL02:
			CLRF	Digit		; clear counter for a new digit
GotLowerLevel2:
; check for number timeout
			CALL	SetNumberTimeout
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotLowerLevel2a
; In ElapsedTime > Number_Timeout then we're here

			CALL	SetDigitTimeout
			GOTO	NumberIsDialed

GotLowerLevel2a:
#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	GotLowerLevelRet
; if high voltage in the line
			CALL	SetDigitTimeout
;			CALL	ClearElapsedTime
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			GOTO	GotUpperLevel
GotLowerLevelRet:
; check 'RESET' button
#if PIC16F84
; reprogram PORTB to input
			MOVLW	_Init_B2
			BSF	STATUS,RP0
			MOVWF	PORTB		; SDA for input
			BCF	STATUS,RP0
			MOVF	PORTB,w
			MOVWF	temp
; reprogram PORTB back to output
			MOVLW	_Init_B1
			BSF	STATUS,RP0
			MOVWF	PORTB		; SDA for input
			BCF	STATUS,RP0
; check the button
			BTFSS	temp,_SDA
			GOTO	Reset
#else
; reprogram GPIO to input
			MOVLW	_TRIS2
			TRIS	GPIO		; SDA for input
			NOP
			MOVF	GPIO,w
			MOVWF	temp
; reprogram GPIO back to output
			MOVLW	_TRIS1
			TRIS	GPIO		; SDA for input
; check the button
			BTFSS	temp,_SDA
			GOTO	Reset
#endif
			GOTO	GotLowerLevel

;--------------------------------------------------------------------
_TimeoutValue	EQU	D'5000'	; 5000x60ms=5min

Timeout5min:
			BSF	Flag,_BeepTone
			CALL	Beep
Timeout5min00:
			CLRWDT
; initialize time counter
			MOVLW	HIGH	_TimeoutValue
			MOVWF	ElapsedTimeH
			MOVLW	LOW	_TimeoutValue
			MOVWF	ElapsedTimeL
Timeout5minCycle:
#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
			GOTO	Timeout5min01
; if low voltage in the line
			GOTO	Timeout5min00

Timeout5min01:
			CALL	Delay60ms
; decrement time counter
			DECFSZ	ElapsedTimeL,f
			GOTO	Timeout5minCycle
#if 0	; debug only
	MOVLW	0x01
	XORWF	PORTA,f
#endif
			DECFSZ	ElapsedTimeH,f
			GOTO	Timeout5minCycle

			GOTO	Init

;--------------------------------------------------------------------
NumberIsDialed:
			CLRWDT
;			CALL	ClearElapsedTime
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL

; if a number is dialed after 'RESET' then consider is as a new code and write it to the EEPROM
			BTFSS	Flag,_EnterCodeMode
			GOTO	NumberIsDialed01
			BCF	Flag,_EnterCodeMode
;
			CALL	EEPROM_Write
			BCF	Flag,_BeepTone
			CALL	Beep
			CALL	EEPROM_Read	; read new code

#if 1
; Check if the new code is written correctly
			CLRF	temp1
			MOVLW	_CodeLength
			MOVWF	temp
CheckWR:
			MOVLW	CodeArea
			MOVWF	FSR
			MOVF	temp1,w
			ADDWF	FSR,f
			MOVF	INDF,w
			MOVWF	DelayValue

			MOVLW	BufCodeArea	; temp
			MOVWF	FSR
			MOVF	temp1,w
			ADDWF	FSR,f
			MOVF	INDF,w
			SUBWF	DelayValue,w
			BTFSS	STATUS,Z
			GOTO	CheckWR_Err
; compare ok for current byte
			INCF	temp1,f		; set the pointer to the next

			DECFSZ	temp,f
			GOTO	CheckWR
; compare OK
			GOTO	NumberIsDialedRet
CheckWR_Err:
			BSF	Flag,_BeepTone
			CALL	Beep
#endif
			GOTO	NumberIsDialedRet
NumberIsDialed01:

#if 0
; check for special codes
; '98'
			MOVLW	0x02
			SUBWF	NumberOfDigitsEntered,w
			BTFSS	STATUS,Z
			GOTO	Confirmation
;
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	0x09
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	Confirmation
			INCF	FSR,f
			MOVLW	0x08
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	Confirmation
; got the right code
			CALL	Beep
#endif
; if only the code is entered
			BTFSC	Flag,_NumberIsEmpty
			GOTO	Timeout5min
NumberIsDialedRet:
			GOTO	Confirmation
;--------------------------------------------------------------------
Confirmation:
#if DEBUG
	MOVLW	0x07
	MOVWF	PORTA
#endif
#if 0
; Confirm that the number dialed was ok (dialing was enabled by entering code)
; check the mentioned condition
			MOVLW	1<<_BlockDialing
			ANDWF	Flag,w
			BTFSC	STATUS,Z
			CALL	Beep
#endif
			GOTO	Init

;--------------------------------------------------------------------
Fuck:
		CALL	Beep
		GOTO	Beep
#if DEBUG
Test:
#if PIC16F84
			BCF	RAMportB,_OH_Out
			BTFSC	PORTB,_NOT_OH_In
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB		
#else
			BCF	GPIO,_OH_Out
			BTFSC	GPIO,_NOT_OH_In
			BSF	GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			RETLW	0x00
#endif

;
;--------------------------------------------------------------------
#if !PIC16F84
		ORG	0x1FF	; 
	movlw	0x88
;		GOTO	PowerUp
; this address contains calibration value
; it should never be overwritten
#endif
		END

