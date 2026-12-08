; Boot loader (Flash Program Memory updater)
; Rev: 2003-0417
; memory used:
;--------------------------------------------------------------------
AddressH                EQU     StringAddressH  ; should be in page0
AddressL                EQU     StringAddressL  ; should be in page0

BootldrDataBuffer       EQU     TTX_DataBuffer  ; any page
Counter                 EQU     ByteCounter
ChecksumH               EQU     RingsCounter
ChecksumL               EQU     RingDataTemp
DataLengthInWordsH      EQU     PDU_DecKeepFSR2H
DataLengthInWordsL      EQU     PDU_DecKeepFSR2L
DataH                   EQU     0
DataL                   EQU     1
CounterH                EQU     ADC_CounterH
WriteEnableFlag         EQU     ADC_CounterL    ; to reduce possibility of accidential write
BldrKeepFSR2H           EQU     KeepFSR2H
BldrKeepFSR2L           EQU     KeepFSR2L

#if CLOCK !=D'7372800'
        ERROR   "Oscillator frequency is not supported"
#endif

;--------------------------------------------------------------------
; For communication routines

#define                 PARITY  0

#define                 RX_PORT         PORTC
#define                 _RX_BIT         _TRX
#define                 TX_PORT         PORTC
#define                 TX_PORT_MEM     LATC
#define                 _TX_BIT         _TTX

; 0 is for MAX232
#define                 T_TX_INVERTED   0
#define                 T_RX_INVERTED   0
;--------------------------------------------------------------------
Bootloader:
; init hardware
                                MOVLB   0x00
; flag to reduce possibility of accidential writing to FLASH memory
        MOVLW   0x12
        MOVWF   WriteEnableFlag
; initialize PORTB

                                BCF     LATB,_PWM_OUT
                                MOVLW   _Init_B
                                MOVWF   TRISB
; initialize PORTC
                                MOVLW   _Init_C
                                MOVWF   TRISC
                                CLRF    INTCON
; init variables
#if T_TX_INVERTED
                        MOVLW   (1<<_TX_BIT)^0xFF
                        ANDWF   TX_PORT_MEM,f
#else
                        MOVLW   1<<_TX_BIT
                        IORWF   TX_PORT_MEM,f
#endif
                        MOVWF   TX_PORT

; turn leds on
                BCF     LATB,_NotBlueLED
                BSF     LATB,_BatteryLED
                BSF     LATB,_WhiteLED
;                       CALL    UserLEDon
;                       CALL    BatteryLEDon
;                       CALL    ME_LEDon
; First time -5 sec wait time
; Wait token '#'
                        RCALL   GetByteFromTerminalFirst
                        BTFSC   STATUS,Z
                        BRA     BootloaderTimeout
                        MOVWF   TempChar
                        SUBLW   '#'
                        BZ      BootloaderContinue01
                        BRA     BootloaderExit
BootloaderContinue:
; Wait token '#'
                        RCALL   GetByteFromTerminalSecond
                        BZ      BootloaderTimeout
                        MOVWF   TempChar
                        SUBLW   '#'
                        BTFSS   STATUS,Z
                        BRA     BootloaderExit
BootloaderContinue01:
                BSF     LATB,_NotBlueLED
;                       CALL    UserLEDoff
; token received
; set pointer
                        LFSR    FSR2,BootldrDataBuffer
; initialize checksum
                        MOVLW   0x5A
                        MOVWF   ChecksumH
                        MOVLW   0xA5
                        MOVWF   ChecksumL
; Send prompt
                        MOVLW   '>'
                        RCALL   T_SendCharB
; init AddressH, AddressL
                        CLRF    AddressH
                        CLRF    AddressL
; Read AddressH, AddressL
; H
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   AddressH,f
; L
                RCALL   ReadHexCharFromTerminal
                        IORWF   AddressH,f
; H
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   AddressL,f
; L
                RCALL   ReadHexCharFromTerminal
                        IORWF   AddressL,f

; verify address range
_UserProgramStartAddress        EQU     0x500

                        MOVLW   HIGH    _UserProgramStartAddress
                        SUBWF   AddressH,w
                        BNC     BootloaderErr   ; if <_UserProgramStartAddress
; init
                        CLRF    DataLengthInWordsH
                        CLRF    DataLengthInWordsL
; Read DataLengthInWordsH,L
; H
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   DataLengthInWordsH,f
; L
                RCALL   ReadHexCharFromTerminal
                        IORWF   DataLengthInWordsH,f
; H
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   DataLengthInWordsL,f
; L
                RCALL   ReadHexCharFromTerminal
                        IORWF   DataLengthInWordsL,f
; verify
                        MOVF    DataLengthInWordsH,w
                        BNZ     BootloaderErr
                        MOVLW   0x20
                        MOVWF   Counter
                        SUBWF   DataLengthInWordsL,w
                        BNZ     BootloaderErr
; verified OK
BootLoaderRead01:
; Read ' '
                        RCALL   ReadByteFromTerminal
                        SUBLW   ' '
                        BNZ     BootloaderErr
; read DataH, DataL
                        CLRF    DataH
                        CLRF    DataL
; H of DataH
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   DataH,f
; L of DataH
                RCALL   ReadHexCharFromTerminal
                        IORWF   DataH,f
; H of DataL
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   DataL,f
; L of DataL
                RCALL   ReadHexCharFromTerminal
                        IORWF   DataL,f
; update checksum
                        MOVF    DataH,w
                        RCALL   UpdateChecksum
                        MOVF    DataL,w
                        RCALL   UpdateChecksum
; place data to buffer
                        MOVF    DataL,w
                        MOVWF   POSTINC2
                        MOVF    DataH,w
                        MOVWF   POSTINC2
; read next word
                        DECFSZ  Counter,f
                        BRA     BootLoaderRead01
; expect ':'
                        RCALL   ReadByteFromTerminal
                        SUBLW   ':'
                        BNZ     BootloaderErr
; read checksum to DataH,DataL
; read DataH, DataL
                        CLRF    DataH
                        CLRF    DataL
; H of DataH
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   DataH,f
; L of DataH
                RCALL   ReadHexCharFromTerminal
                        IORWF   DataH,f
; H of DataL
                RCALL   ReadHexCharFromTerminal
                        SWAPF   WREG,w
                        IORWF   DataL,f
; L of DataL
                RCALL   ReadHexCharFromTerminal
                        IORWF   DataL,f
; expect CR
                        RCALL   ReadByteFromTerminal
                        SUBLW   CR
                        BNZ     BootloaderErr
#if 1
; verify checksum
                        MOVF    DataH,w
                        SUBWF   ChecksumH,w
                        BNZ     BootloaderErr
                        MOVF    DataL,w
                        SUBWF   ChecksumL,w
                        BNZ     BootloaderErr
#endif
; Write buffer to program memory
                        LFSR    FSR2,BootldrDataBuffer
                BCF     LATB,_NotBlueLED
;                       CALL    UserLEDon
                        RCALL   WriteToProgramMemory
                        BZ      BootLoaderWriteError
                BSF     LATB,_NotBlueLED
;                       CALL    UserLEDoff
; continue with next set of data
                        MOVLW   '.'
                        RCALL   T_SendCharB
BootLoaderNext:
                        MOVLW   CR
                        RCALL   T_SendCharB
                        MOVLW   LF
                        RCALL   T_SendCharB
                        BRA     BootloaderContinue
BootLoaderWriteError:
                CLRWDT
; turn LEDs on
                BCF     LATB,_NotBlueLED
                BSF     LATB,_BatteryLED
                BSF     LATB,_WhiteLED
                        BRA     BootLoaderWriteError
BootloaderErr:
; try again
                        MOVLW   'E'
                        RCALL   T_SendCharB
                        BRA     BootLoaderNext
BootloaderTimeout:
                        BRA     BootloaderExit
;--------------------------------------------------------------------
ReadHexCharFromTerminal:
                        RCALL   ReadByteFromTerminal
                        RCALL   ConvertCharToHexB
                        BNZ     ReadHexCharFromTerminalRet
                        POP
                        BRA     BootloaderErr
ReadHexCharFromTerminalRet:
                        RETURN

;--------------------------------------------------------------------
; in: w='0'..'9', 'A'..'F' (valid range)
; out:  w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToHexB:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BC      ConvertDialCharToDigitErrB

                        MOVF    temp,w
                        SUBLW   '9'
                        BNC     ConvertDialCharToDigitErrB
                        MOVLW   '0'
                        SUBWF   temp,w
ConvertDialCharToDigitRetB:
                        BCF     STATUS,Z
                        RETURN
ConvertDialCharToDigitErrB:
                        MOVF    temp,w
                        SUBLW   'A'-1
                        BC      ConvertDialCharToDigitErr1B
                        MOVF    temp,w

                        SUBLW   'F'
                        BNC     ConvertDialCharToDigitErr1B
                        MOVLW   'A'
                        SUBWF   temp,w
                        ADDLW   0x0A
                        BRA     ConvertDialCharToDigitRetB
ConvertDialCharToDigitErr1B:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; reads byte from terminal with echo 
; jumps to BootloaderErr on terminal timeout
GetByteFromTerminalFirst:
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
; about 5sec
_Timeout5s              EQU     0x4FCA  ; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_Timeout5sG             EQU     0x08    ; 
; Set timeout value
                        MOVLW   _Timeout5sG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _Timeout5s
                        MOVWF   TimeoutH
                        MOVLW   LOW     _Timeout5s
                        MOVWF   TimeoutL
                        BRA     GetByteFromTerm01B

GetByteFromTerminalSecond:
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
; Set timeout value
; about 30sec
_Timeout30s             EQU     0xDEC0  ; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_Timeout30sG            EQU     0x31    ; 
                        MOVLW   _Timeout30sG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _Timeout30s
                        MOVWF   TimeoutH
                        MOVLW   LOW     _Timeout30s
                        MOVWF   TimeoutL
                        BRA     GetByteFromTerm01B

ReadByteFromTerminal:
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
; about 30sec
; Set timeout value
                        MOVLW   _Timeout30sG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _Timeout30s
                        MOVWF   TimeoutH
                        MOVLW   LOW     _Timeout30s
                        MOVWF   TimeoutL
ReadByteFromTerminal00:
                        RCALL   GetByteFromTerm01B
                        BTFSS   STATUS,Z
                        BRA     ReadByteFromTerminal01
                        POP
                        BRA     BootloaderErr
ReadByteFromTerminal01:
                        BRA     T_SendCharB
GetByteFromTerm01B:
                        CLRWDT
#if T_RX_INVERTED
                        BTFSC   RX_PORT,_RX_BIT
#else
                        BTFSS   RX_PORT,_RX_BIT
#endif
                        BRA     GetByteFromTerm03B
; still no data
; Check timeout
                        DECF    TimeoutL,f
                        INCF    TimeoutL,w
                        BNZ     GetByteFromTerm01B      ; continue waiting
                        DECF    TimeoutH,f
                        INCF    TimeoutH,w
                        BNZ     GetByteFromTerm01B      ; continue waiting
                        DECF    TimeoutG,f
                        INCF    TimeoutG,w
                        BNZ     GetByteFromTerm01B      ; continue waiting
; timeout expired
                        BSF     STATUS,Z
                        BRA     GetByteFromTermFinB
GetByteFromTerm03B:
; get data
                        RCALL   T_GetChar_B
GetChar_RetB:
                        BCF     STATUS,Z
GetByteFromTermFinB:
                        RETURN

;--------------------------------------------------------------------
; in: W
; in/out: ChecksumH, ChecksumL
UpdateChecksum:
                        ADDWF   ChecksumL,f
                        ADDWF   ChecksumH,f
                        INCF    ChecksumH,f
                        RETURN

#if 1
;--------------------------------------------------------------------
; in: AddressH, AddressL - where to write to
; in: FSR2 - data to write (block of 32 words)
; out: zero flag is set if error
WriteToProgramMemory:
; Program memory write routine
                        MOVLW   0x00            ; CODE_ADDR_UPPER ; Load TBLPTR with the base
                        MOVWF   TBLPTRU                 ; address of the memory block
                        MOVF    AddressH,w      ; MOVLW CODE_ADDR_HIGH
                        MOVWF   TBLPTRH
                        MOVF    AddressL,w      ; MOVLW CODE_ADDR_LOW
                        MOVWF   TBLPTRL
; keep FSR2
                MOVFF   FSR2H,BldrKeepFSR2H
                MOVFF   FSR2L,BldrKeepFSR2L
; ERASE_BLOCK:
                        BSF     EECON1,EEPGD ; point to FLASH program memory
                        BCF     EECON1,CFGS ; access FLASH program memory
; check enable write flag
        MOVLW   0x12
        SUBWF   WriteEnableFlag,w
        BTFSS   STATUS,Z
        BRA     BootloaderExit
                        BSF     EECON1,WREN ; enable write to memory
                        BSF     EECON1,FREE ; enable Row Erase operation
                        BCF     INTCON,GIE ; disable interrupts
                        MOVLW   0x55
                        MOVWF   EECON2 ; write 55h
                        MOVLW   0xAA
                        MOVWF   EECON2 ; write AAh
                        BSF     EECON1,WR ; start erase (CPU stall)
                        BSF     INTCON,GIE ; re-enable interrupts
                        TBLRD*- ; dummy read decrement
;WRITE_BUFFER_BACK:
                        MOVLW   8 ; number of write buffer groups of 8 bytes
                        MOVWF   CounterH
PROGRAM_LOOP:
                        MOVLW   8 ; number of bytes in holding register
                        MOVWF   Counter
WRITE_WORD_TO_HREGS:
                        MOVF    POSTINC2,w              ; get low byte of buffer data
                        MOVWF   TABLAT          ; present data to table latch
                        TBLWT+*                 ; write data, perform a short write
                                                ; to internal TBLWT holding register.
                        DECFSZ  Counter,f       ; loop until buffers are full
                        BRA     WRITE_WORD_TO_HREGS
;PROGRAM_MEMORY
                        BSF     EECON1,EEPGD ; point to FLASH program memory
                        BCF     EECON1,CFGS ; access FLASH program memory
; check enable write flag
        MOVLW   0x12
        SUBWF   WriteEnableFlag,w
        BTFSS   STATUS,Z
        BRA     BootloaderExit
                        BSF     EECON1,WREN ; enable write to memory
                        BCF     INTCON,GIE ; disable interrupts
                        MOVLW   0x55
                        MOVWF   EECON2 ; write 55h
                        MOVLW   0xAA
                        MOVWF   EECON2 ; write AAh
                        BSF     EECON1,WR ; start program (CPU stall)
                        BSF     INTCON,GIE ; re-enable interrupts

                        DECFSZ  CounterH,f ; loop until done
                        BRA     PROGRAM_LOOP
                        BCF     EECON1,WREN ; disable write to memory
; verify written data
                        MOVLW   0x00            ; CODE_ADDR_UPPER ; Load TBLPTR with the base
                        MOVWF   TBLPTRU                 ; address of the memory block
                        MOVF    AddressH,w      ; MOVLW CODE_ADDR_HIGH
                        MOVWF   TBLPTRH
                        MOVF    AddressL,w      ; MOVLW CODE_ADDR_LOW
                        MOVWF   TBLPTRL

                MOVFF   BldrKeepFSR2H,FSR2H
                MOVFF   BldrKeepFSR2L,FSR2L

                        MOVLW   8 ; number of write buffer groups of 8 bytes
                        MOVWF   CounterH
PROGRAM_LOOP_VFY:
                        MOVLW   8 ; number of bytes in holding register
                        MOVWF   Counter
VERIFY_WORD:
                        TBLRD*+                 ; 
                        MOVF    POSTINC2,w      ; 
                        SUBWF   TABLAT,w        ;
                        BNZ     WriteToProgramMemoryErr
                                                ;
                        DECFSZ  Counter,f       ; loop
                        BRA     VERIFY_WORD
                        DECFSZ  CounterH,f ; loop until done
                        BRA     PROGRAM_LOOP_VFY
; result is OK
                        BCF     STATUS,Z
                        RETLW   0xFF
WriteToProgramMemoryErr:
        CLRF    WriteEnableFlag
                        BSF     STATUS,Z
                        RETLW   0x00
#endif
; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendCharB:
; software implemented serial communications

                        MOVWF   TempChar        ; remember value
; Send 'Start' bit
                        ANDLW   0x00
                        CALL    T_TX_Out_B

                        MOVLW   0x01
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x02
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x04
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x08
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x10
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x20
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x40
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
                        MOVLW   0x80
                        ANDWF   TempChar,w
                        RCALL   T_TX_Out_B
#if PARITY
; send PARITY bit
                        MOVLW   (1<<_Parity)    ; just test bit
                        ANDWF   Flag,w
                        RCALL   T_TX_Out_B
#endif
; Send 'Stop' bit
                        MOVLW   0x01
                        BCF     STATUS,Z
                        RCALL   T_TX_Out_B
; to avoid false alarms when send several chars in sequence
                        MOVLW   0x01
                        BCF     STATUS,Z
                        RCALL   T_TX_Out_B
; set TX back to 1
                        MOVF    TempChar,w
                        RETURN

;--------------------------------------------------------------------
T_TX_Out_B:
                        BCF     TX_PORT_MEM,_TX_BIT
#if T_TX_INVERTED
                        BTFSC   STATUS,Z                ; *
#else
                        BTFSS   STATUS,Z                ; *
#endif
                        BSF     TX_PORT_MEM,_TX_BIT
                        MOVF    TX_PORT_MEM,w
                        MOVWF   TX_PORT
                        NOP
                        BRA     RS232_Delay2TB
RS232_Delay2RB:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     RS232_Delay2B
;--------------------------------------------------------------------
RS232_Delay2TB:
RS232_Delay2B:
; p-10 commands here
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'7372800'
;#if _BAUD_RATE==D'57600'
; period=32
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
#else
        ERROR   "unsupported BAUD_RATE"
#endif
                        RETURN

;--------------------------------------------------------------------
RS232_DelayB:   ; h-6 commands here (incl. CALL)
#if CLOCK==D'7372800'
;#if _BAUD_RATE==D'57600'
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
#else
        ERROR   "unsupported BAUD_RATE"
#endif
                        RETURN
;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; 
;T_GetCharB:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_GetChar_B:
#if PARITY
                        BSF     Flag,_Parity
#endif
                        CLRF    RX_TempChar
                        RCALL   RS232_DelayB
; check RX line
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BRA     T_RX_Error_B
                        RCALL   RS232_Delay2RB
; Get 8 bits
; 0
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,0
                        RCALL   RS232_Delay2RB
; 1
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,1
                        RCALL   RS232_Delay2RB
; 2
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,2
                        RCALL   RS232_Delay2RB
; 3
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,3
                        RCALL   RS232_Delay2RB
; 4
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,4
                        RCALL   RS232_Delay2RB
; 5
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,5
                        RCALL   RS232_Delay2RB
; 6
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,6
                        RCALL   RS232_Delay2RB
; 7
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BSF     RX_TempChar,7
                        RCALL   RS232_Delay2RB

#if PARITY
#if T_RX_INVERTED
                        BTFSS   RX_PORT,_RX_BIT
#else
                        BTFSC   RX_PORT,_RX_BIT
#endif
                        BCF     Flag,_Parity
                        RCALL   RS232_Delay2RB
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
                        BTFSC   RX_PORT,_RX_BIT
#else
                        BTFSS   RX_PORT,_RX_BIT
#endif
T_RX_Error_B:           MOVLW   0x00

                        MOVF    RX_TempChar,w
                        RETURN
;--------------------------------------------------------------------
BootloaderExit:
                CLRF    WriteEnableFlag
; turn LEDs off
                BSF     LATB,_NotBlueLED
                BCF     LATB,_BatteryLED
                BCF     LATB,_WhiteLED
; continue normal flow of operation
; jump to user code
