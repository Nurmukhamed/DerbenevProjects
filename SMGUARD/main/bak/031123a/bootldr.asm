; Boot loader (Flash Program Memory updater)
; Rev: 2003-1026
; memory used:
;--------------------------------------------------------------------
AddressH		EQU	StringAddressH
AddressL		EQU	StringAddressL

BootldrDataBuffer	EQU	TTX_DataBuffer
Counter			EQU	ByteCounter
ChecksumH		EQU	RingsCounter
ChecksumL		EQU	RingDataTemp
DataLengthInWordsH	EQU	PDU_DecKeepFSR2H
DataLengthInWordsL	EQU	PDU_DecKeepFSR2L
DataH			EQU	0
DataL			EQU	1
CounterH		EQU	ADC_CounterH

;--------------------------------------------------------------------
Bootloader:
; init variables
			RCALL	PowerOnInit
			CALL	InitSerial
; turn leds on
			CALL	UserLEDon
			CALL	BatteryLEDon
			CALL	ME_LEDon
; First time -5 sec wait time
; Wait token '#'
			CALL	GetByteFromTerminalFirst
			BTFSC	STATUS,Z
			BRA	BootloaderTimeout
			MOVWF	TempChar
			SUBLW	'#'
			BTFSS	STATUS,Z
			BRA	BootloaderExit
			BRA	BootloaderContinue01
BootloaderContinue:
; Wait token '#'
			CALL	GetByteFromTerminalSecond
			BTFSC	STATUS,Z
			BRA	BootloaderTimeout
			MOVWF	TempChar
			SUBLW	'#'
			BTFSS	STATUS,Z
			BRA	BootloaderExit
BootloaderContinue01:
			CALL	UserLEDoff
; token received
; set pointer
			LFSR	FSR2,BootldrDataBuffer
; initialize checksum
			MOVLW	0x5A
			MOVWF	ChecksumH
			MOVLW	0xA5
			MOVWF	ChecksumL
; Send prompt
			MOVLW	'>'
			CALL	T_SendChar
; init AddressH, AddressL
			CLRF	AddressH
			CLRF	AddressL
; Read AddressH, AddressL
; H
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			SWAPF	WREG,w
			IORWF	AddressH,f
; L
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			IORWF	AddressH,f
; H
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			SWAPF	WREG,w
			IORWF	AddressL,f
; L
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			IORWF	AddressL,f

;	MOVF	AddressH,w
;	CALL	DisplayHexValueT
;	MOVF	AddressL,w
;	CALL	DisplayHexValueT
;	CALL	WriteToProgramMemory
;aaa:
;	clrwdt
;	bra	aaa

; verify address range
; $$$
_UserProgramStartAddress	EQU	0x500

			MOVLW	HIGH	_UserProgramStartAddress
			SUBWF	AddressH,w
			BNC	BootloaderErr
#if 0
; update checksum
			MOVF	AddressH,w
			RCALL	UpdateChecksum
			MOVF	AddressL,w
			RCALL	UpdateChecksum
#endif
; init
			CLRF	DataLengthInWordsH
			CLRF	DataLengthInWordsL
; Read DataLengthInWordsH,L
; H
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			SWAPF	WREG,w
			IORWF	DataLengthInWordsH,f
; L
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			IORWF	DataLengthInWordsH,f
; H
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			SWAPF	WREG,w
			IORWF	DataLengthInWordsL,f
; L
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			IORWF	DataLengthInWordsL,f
; verify
			MOVLW	0x00
			SUBWF	DataLengthInWordsH,w
			BTFSS	STATUS,Z
			BRA	BootloaderErr
			MOVLW	0x20
			SUBWF	DataLengthInWordsL,w
			BTFSS	STATUS,Z
			BRA	BootloaderErr
; verified OK
#if 0
; update checksum
			MOVF	DataLengthInWordsH,w
			RCALL	UpdateChecksum
			MOVF	DataLengthInWordsL,w
			RCALL	UpdateChecksum
#endif
; 
			MOVLW	0x20
			MOVWF	Counter
BootLoaderRead01:
; Read ' '
			RCALL	ReadByteFromTerminal
			SUBLW	' '
			BTFSS	STATUS,Z
			BRA	BootloaderErr
; read DataH, DataL
			CLRF	DataH
			CLRF	DataL
; H of DataH
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BTFSC	STATUS,Z
			BRA	BootloaderErr
			SWAPF	WREG,w
			IORWF	DataH,f
; L of DataH
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			IORWF	DataH,f
; H of DataL
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			SWAPF	WREG,w
			IORWF	DataL,f
; L of DataL
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			IORWF	DataL,f
; update checksum
			MOVF	DataH,w
			RCALL	UpdateChecksum
			MOVF	DataL,w
			RCALL	UpdateChecksum
; place data to buffer
			MOVF	DataL,w
			MOVWF	POSTINC2
			MOVF	DataH,w
			MOVWF	POSTINC2
; read next word
			DECFSZ	Counter,f
			BRA	BootLoaderRead01
;	movlw	'f'
;	call	T_SendChar
; expect ':'
			RCALL	ReadByteFromTerminal
			SUBLW	':'
			BNZ	BootloaderErr
; read checksum to DataH,DataL
; read DataH, DataL
			CLRF	DataH
			CLRF	DataL
; H of DataH
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			SWAPF	WREG,w
			IORWF	DataH,f
; L of DataH
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			IORWF	DataH,f
; H of DataL
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			SWAPF	WREG,w
			IORWF	DataL,f
; L of DataL
			RCALL	ReadByteFromTerminal
			RCALL	ConvertCharToHex
			BZ	BootloaderErr
			IORWF	DataL,f
; expect CR
			RCALL	ReadByteFromTerminal
			SUBLW	CR
			BNZ	BootloaderErr
#if 0
; delete this
; display checksum
		MOVLW	LF
		CALL	T_SendChar
		MOVF	ChecksumH,w
		CALL	DisplayHexValueT
		MOVF	ChecksumL,w
		CALL	DisplayHexValueT
#endif
#if 1
; verify checksum
			MOVF	DataH,w
			SUBWF	ChecksumH,w
			BNZ	BootloaderErr
			MOVF	DataL,w
			SUBWF	ChecksumL,w
			BNZ	BootloaderErr
#endif
; Write buffer to program memory
			LFSR	FSR2,BootldrDataBuffer
			CALL	UserLEDon
			RCALL	WriteToProgramMemory
			CALL	UserLEDoff
; continue with next set of data
			MOVLW	'.'
			CALL	T_SendChar
BootLoaderNext:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
			GOTO	BootloaderContinue
BootloaderErr:
; try again
			MOVLW	'E'
			CALL	T_SendChar
			BRA	BootLoaderNext
BootloaderTimeout:
			BRA	BootloaderExit
;--------------------------------------------------------------------
; reads byte from terminal with echo 
; jumps to BootloaderErr on terminal timeout
GetByteFromTerminalFirst:
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
; about 5sec
_Timeout5s		EQU	0x4FCA	; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_Timeout5sG		EQU	0x08	; 
; Set timeout value
			MOVLW	_Timeout5sG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout5s
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout5s
			MOVWF	TimeoutL
			GOTO	GetByteFromTerm01

GetByteFromTerminalSecond:
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
; Set timeout value
; about 30sec
_Timeout30s		EQU	0xDEC0	; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_Timeout30sG		EQU	0x31	; 
			MOVLW	_Timeout30sG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout30s
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout30s
			MOVWF	TimeoutL
			GOTO	GetByteFromTerm01

ReadByteFromTerminal:
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
; about 30sec
; Set timeout value
			MOVLW	_Timeout30sG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout30s
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout30s
			MOVWF	TimeoutL
ReadByteFromTerminal00:
			CALL	GetByteFromTerm01
			BTFSS	STATUS,Z
			BRA	ReadByteFromTerminal01
			POP
			BRA	BootloaderErr
ReadByteFromTerminal01:
			GOTO	T_SendChar

;--------------------------------------------------------------------
; in: W
; in/out: ChecksumH, ChecksumL
UpdateChecksum:
			ADDWF	ChecksumL,f
			ADDWF	ChecksumH,f
			INCF	ChecksumH,f
			RETURN

#if 1
;--------------------------------------------------------------------
; in: AddressH, AddressL - where to write to
; in: FSR2 - data to write (block of 32 words)
WriteToProgramMemory:
; Program memory write routine
			MOVLW	0x00		; CODE_ADDR_UPPER ; Load TBLPTR with the base
			MOVWF	TBLPTRU 		; address of the memory block
			MOVF	AddressH,w	; MOVLW	CODE_ADDR_HIGH
			MOVWF	TBLPTRH
			MOVF	AddressL,w	; MOVLW CODE_ADDR_LOW
			MOVWF	TBLPTRL
; ERASE_BLOCK:
			BSF	EECON1,EEPGD ; point to FLASH program memory
			BCF	EECON1,CFGS ; access FLASH program memory
			BSF	EECON1,WREN ; enable write to memory
			BSF	EECON1,FREE ; enable Row Erase operation
			BCF	INTCON,GIE ; disable interrupts
			MOVLW	0x55
			MOVWF	EECON2 ; write 55h
			MOVLW	0xAA
			MOVWF	EECON2 ; write AAh
			BSF	EECON1,WR ; start erase (CPU stall)
			BSF	INTCON,GIE ; re-enable interrupts
			TBLRD*- ; dummy read decrement
WRITE_BUFFER_BACK:
			MOVLW	8 ; number of write buffer groups of 8 bytes
			MOVWF	CounterH
PROGRAM_LOOP:
			MOVLW	8 ; number of bytes in holding register
			MOVWF	Counter
WRITE_WORD_TO_HREGS:
			MOVF	POSTINC2,w		; get low byte of buffer data
			MOVWF	TABLAT		; present data to table latch
			TBLWT+*			; write data, perform a short write
						; to internal TBLWT holding register.
			DECFSZ	Counter,f	; loop until buffers are full
			BRA	WRITE_WORD_TO_HREGS
;PROGRAM_MEMORY
			BSF	EECON1,EEPGD ; point to FLASH program memory
			BCF	EECON1,CFGS ; access FLASH program memory
			BSF	EECON1,WREN ; enable write to memory
			BCF	INTCON,GIE ; disable interrupts
			MOVLW	0x55
			MOVWF	EECON2 ; write 55h
			MOVLW	0xAA
			MOVWF	EECON2 ; write AAh
			BSF	EECON1,WR ; start program (CPU stall)
			BSF	INTCON,GIE ; re-enable interrupts

			DECFSZ	CounterH,f ; loop until done
			BRA	PROGRAM_LOOP
			BCF	EECON1,WREN ; disable write to memory
			RETURN
#endif

BootloaderExit:
; turn LEDs off
			CALL	UserLEDoff
			CALL	BatteryLEDoff
			CALL	ME_LEDoff
; continue normal flow of operation (reset)
