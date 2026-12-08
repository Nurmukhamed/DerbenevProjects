         LIST P=16C54
;************************************************************ 
;       2-Wire Byte Write With Data Polling Program (129 bytes)
;
;       This program demonstrates how to interface a  
;       Microchip PIC 16c54 to a 24LCXX Serial EE device.
;       This program performs a byte write operation on 8 
;       consecutive addresses using the data polling method 
;       to determine when the write cycle is complete.
;
;       When writing to a serial E² device, there are 2 
;       ways to handle the internal timed write cycle
;       time of the device.  The simplest method is 
;       simply to wait until the maximum cycle time
;       is exceeded before attempting another command.
;       The other, more efficient method is known as "data
;       polling."  Data polling is done by sending a start
;       bit and control byte to the part after the write 
;       cycle has been initiated by a stop bit.  If the ack bit
;       is low, then the device is through writing, otherwise 
;       the the sequence is repeated.  If no low acknowledge 
;       is found within 40 attempts (about 10 milliseconds) 
;       then the routine times out and sets the timeout 
;       LED (pin 1) high. 
;
;       As an option, the user can connect a LED to pin 1
;       on the PIC (use about a 1K resistor in series) as a 
;       timeout indicator.  This LED will come on if the
;       data polling is unsuccessful and the device being
;       programmed does not respond.  This can be tested by
;       simply running the program with no part in the socket.
;
;       Timing is based on using the PIC in 'XT' mode
;       using a 4Mhz crystal.  Clock speeds to the serial EE 
;       will be approximately 40 Khz for this setup.
;
;        PIC to Serial EE Connections:
;
;           PIC          Serial EE
;       ------------    ------------
;       Pin 12 (RB6) -->  SCLK
;       Pin 13 (RB7) -->  SDATA
;
;       Pin 1  (RA2) -->  Write cycle timeout fail LED (optional)
;
;************************************************************
;           Register Definitions
;************************************************************
port_a  equ     5h     ; port 5 (port_a) used LEDs
port_b  equ     6h     ; port 6 (port_b) used for data and 
                       ; clock lines
eeprom  equ    0ah     ; bit buffer
bycnt   equ    0bh     ; byte counter for read mode
addr    equ    0ch     ; address counter
datai   equ    0dh     ; data input register
datao   equ    0eh     ; data output register
slave   equ    0fh     ; device address (1010xxx0)
txbuf   equ    10h     ; transmit buffer
count   equ    11h     ; bit counter
bcount  equ    12h     ; byte counter
loops   equ    15h     ; delay loop counter
loops2  equ    16h     ; delay loop counter
pollcnt equ    17h     ; data polling counter
;************************************************************
;           Bit Definitions
;************************************************************
di      equ    7       ; eeprom input bit
do      equ    6       ; eeprom output bit
sdata   equ    7       ; serial EE data line (port_b,pin 13)
sclk    equ    6       ; serail EE clock line (port_b,pin 12)
timeout equ    2       ; write cycle timeout fail LED, port_a (pin 1)
ackf    equ    1       ; acknowledge fail LED, port_a (pin 18)
;************************************************************
;
        org    01ffh   ; set reset vector
        goto   PWRUP
        org    000h    ; 
        goto   PWRUP  
;
;*************************************************************
;       DELAY ROUTINE
;       This routine takes the value in 'loops'
;       and multiplies it times 1 millisecond to
;       determine delay time.  
;*************************************************************
WAIT
;
top      movlw   .110           ; timing adjustment variable
         movwf   loops2
top2     nop                    ; sit and wait
         nop
         nop
         nop
         nop
         nop
         decfsz  loops2         ; inner loops complete?
         goto    top2           ; no, go again
                                ;
         decfsz  loops          ; outer loops complete?
         goto    top            ; no, go again
         retlw   0              ; yes, return from sub
;
;**************************************************************
;       Start Bit Subroutine
;       this routine generates a start bit
;       (Low going data line while clock is high)          
;**************************************************************
;
BSTART
         bsf     port_b,sdata   ; make sure data is high
         movlw   b'00111111'
         tris    port_b         ; set data and clock lines for output
         bcf     port_b,sclk    ; make sure clock is low
         nop
         bsf     port_b,sclk    ; set clock high
         nop
         nop
         nop
         nop
         nop
         bcf     port_b,sdata   ; data line goes low during
                                ; high clock for start bit
         nop
         nop
         nop
         nop
         nop                    ; timing adjustment
         bcf     port_b,sclk    ; start clock train
         nop
         nop
         retlw   0
         ;
;************************************************************
;       Stop Bit Subroutine
;       This routine generates a stop bit
;       (High going data line while clock is high)
;************************************************************
BSTOP
         movlw   b'00111111'    ;
         tris    port_b         ; set data/clock lines as outputs
         bcf     port_b,sdata   ; make sure data line is low
         nop
         nop
         nop
         bsf     port_b,sclk    ; set clock high
         nop
         nop    
         nop
         bsf     port_b,sdata   ; data goes high while clock high
                                ; for stop bit
         nop
         nop
         bcf     port_b,sclk    ; set clock low again
         nop
         nop
         nop
         retlw   0
;
;*************************************************************
;       BITOUT routine takes one bit of data in 'do' and
;       transmits it to the serial EE device
;*************************************************************
BITOUT
         movlw   b'00111111'    ; set data,clock as outputs
         tris    port_b
         btfss   eeprom,do      ; check for state of data bit to xmit
         goto    bitlow         ; 
         bsf     port_b,sdata   ; set data line high 
         goto    clkout         ; go toggle the clock
                                ;
bitlow   bcf     port_b,sdata   ; output a low bit     
clkout   bsf     port_b,sclk    ; set clock line high
         nop
         nop
         nop
         nop
         bcf     port_b,sclk    ; return clock line low
         retlw   0
;
;                   End of Subroutine
;                                                              
;**************************************************************
;       BITIN routine reads one bit of data from the 
;       serial EE device and stores it in 'di'
;**************************************************************
BITIN
         bsf     eeprom,di      ; assume input bit is high
         movlw   b'10111111'    ; make sdata an input line
         tris    port_b
         bsf     port_b,sdata   ; set sdata line for input
         bsf     port_b,sclk    ; set clock line high
         nop                    ; just sit here a sec
         nop
         nop
         nop
         nop                    ;
         btfss   port_b,sdata   ; read the data bit
         bcf     eeprom,di      ; input bit was low
         bcf     port_b,sclk    ; set clock line low
                                ;
         retlw   0              ; 
;
;****************************************************************
;       Transmit Data Subroutine
;       This routine takes the byte of data stored in the
;       'datao' register and transmits it to the serial EE device.
;       It will then send 1 more clock to the serial EE for the
;       acknowledge bit.  If the ack bit from the part was low
;       then the transmission was sucessful.  If it is high, then
;       the device did not send a proper ack bit and the ack
;       fail LED will be turned on.
;****************************************************************
TX
         movlw   .8
         movwf   count          ; set the #bits to 8
         ;
TXLP
         bcf     eeprom,do      ; assume bit out is low
         btfsc   txbuf,7        ; is bit out really low?
         bsf     eeprom,do      ; otherwise data bit =1
         call    BITOUT         ; serial data out
         rlf     txbuf          ; rotate txbuf left
         decfsz  count          ; 8 bits done?
         goto    TXLP           ; no - go again
         call    BITIN          ; read ack bit
         ;
         retlw   0
;                    ;    
;****************************************************************
;       Power up routine
;       This is the program entry point, which in this case simply
;       sets the port_a I/O lines and directs control to the
;       write routine.
;****************************************************************
PWRUP
          movlw  b'00000000'
          tris   port_a         ; set port A as all output
          clrf   port_a         ; all output lines low
          goto   WRBYTE

;****************************************************************
;       Byte Write Routine with data polling technique
;
;       This routine writes the data in "datao" to 
;       8 consecutive bytes in the serial EE device starting
;       at address 00. To determine when the write cycle time
;       of the device, the 'data polling' method is used.  This
;       involves sending a start bit and control byte to the part
;       and checking for an acknowledge.  If the ack bit is low, then
;       the device is through writing, otherwise the the sequence
;       is repeated.  If no low acknowledge is found within 40
;       attempts (about 10 milliseconds) then the routine times
;       out and sets the timeout LED (pin 18) high.  This program
;       will repeat forever.
;       
;*****************************************************************
;
WRBYTE
;                            
         clrf    port_a         ; all LEDs off
         movlw   b'10100000'    ; set slave address and write mode
         movwf   slave
         movlw   b'10101010'    ; set data to write as AAh
         movwf   datao
         movlw   .8             ; set number of bytes
         movwf   bcount         ; to write as to 8    
         clrf    addr           ; set starting address to 00 
                                ;
byte     call    BSTART         ; generate start bit
         movf    slave,w        ; move slave address
         movwf   txbuf          ; into transmit buffer
         call    TX             ; and send it        
         movf    addr,w         ; move word address
         movwf   txbuf          ; into transmit buffer
         call    TX             ; and send it        
         movf    datao,w        ; move data byte
         movwf   txbuf          ; to tranmit buffer
         call    TX             ; and transmit it
         call    BSTOP          ; generate stop bit
                                ;
                                ; now start polling for a low ack bit
                                ;
         movlw   .40            ;
         movwf   pollcnt        ; set max number of times to poll as 40
poll     call    BSTART         ; generate start bit
         movlw   b'10100000'    ; move slave address (write mode)
         movwf   txbuf          ; into transmit buffer
         call    TX             ; and send it        
         btfss   eeprom,di      ; was the ack bit low?
         goto    exitpoll       ; yes, do another byte
         decfsz  pollcnt        ; is poll counter down to zero?
         goto    poll           ; no, poll again.  Other wise the part is
         bsf     port_a,timeout ; not responding in time so set timeout
                                ; LED and continue on 
                                ;
exitpoll incf    addr           ; add 1 to address counter
         decfsz  bcount         ; all 8 bytes written?
         goto    byte           ; no, do another byte
         goto    WRBYTE         ; yes, start over
;
;
END              
         


