;--------------------------------------------------------------------
; I2C Communication Routines

#define SCL	LATC,_PC_DS_SCL
#define SDA_OUT	LATC,_PC_DS_SDA
;#define SDA_IN	PORTC,_PC_DS_SDA

#define TRIS_SCL	TRISC,_PC_DS_SCL
#define TRIS_SDA	TRISC,_PC_DS_SDA

;--------------------------------------------------------------------
DS1307_Init:
		MOVLW	0x00
		MOVWF	EE_ADDR
		CALL	DSTIME_READ_BYTE

		BCF	EE_DATA,7		; enable oscillator (CH bit=0)
		CALL	DSTIME_SAVE_BYTE

		MOVLW	0x07
		MOVWF	EE_ADDR
		MOVLW	b'10010000'		; enable SQW output signal (1Hz)
		MOVWF	EE_DATA
		CALL	DSTIME_SAVE_BYTE	;7

		RETURN

;--------------------------------------------------------------------
INIT_TIMER
		CLRF	EE_ADDR
		CLRF	EE_DATA
		CALL	DSTIME_SAVE_BYTE 	;0

		INCF	EE_ADDR,F
		CALL	DSTIME_SAVE_BYTE	;1

		INCF	EE_ADDR,F
		CALL	DSTIME_SAVE_BYTE	;2

		INCF	EE_ADDR,F
		CALL	DSTIME_SAVE_BYTE	;3

		INCF	EE_ADDR,F
		CALL	DSTIME_SAVE_BYTE	;4

		INCF	EE_ADDR,F
		CALL	DSTIME_SAVE_BYTE	;5

		INCF	EE_ADDR,F
		CALL	DSTIME_SAVE_BYTE	;6

		INCF	EE_ADDR,F		;7 CONTROL register
		MOVLW	b'10010000'		; 
		MOVWF	EE_DATA
		goto	DSTIME_SAVE_BYTE	;7

		;RETURN 

;--------------------------------------------------------------------
;Примеры использования процедур I2C
;--------------------------------------------------------------------
; in: EE_ADDR
; out: EE_Data
DSTIME_READ_BYTE
 	CALL    i2c_start

	MOVLW	0xD0
    MOVWF	_i2c_byte 	;          // control байт с битом WR
    CALL	i2c_write

    MOVF 	EE_ADDR,W
    MOVWF 	_i2c_byte    ;  младший байт адреса памяти
    CALL    i2c_write;  

    CALL    i2c_start;
	MOVLW	0xD1
    MOVWF	_i2c_byte    ;// control байт с битом RD
    CALL    i2c_write

    CALL    i2c_read

    CALL    i2c_stop

    MOVF 	_i2c_byte,W
    MOVWF 	EE_DATA

		RETURN

;--------------------------------------------------------------------
DSTIME_SAVE_BYTE

    CALL        i2c_start

	MOVLW	0xD0
    MOVWF	_i2c_byte;        ; //control байт с битом WR
    CALL        i2c_write

    MOVF 	EE_ADDR,W
    MOVWF 	_i2c_byte         ;// младший байт адреса памяти
    CALL        i2c_write
  
    MOVF 	EE_DATA,W
    MOVWF 	_i2c_byte         ;// записываемые данные
    CALL        i2c_write              

    GOTO        i2c_stop

;		RETURN

;--------------------------------------------------------------------
;Подпрограммы для работы с шиной I2C   . 100 kHz ДЛЯ 4 мГц ; 
;--------------------------------------------------------------------
;/*--------- начало примера-----------
; Требуется 2 байта ОЗУ - i2c_byte - в него помещается байт,
; который необходимо вывести на шину, в нем оказывается байт, 
; считанный с шины; tmp - счетчик, используемый в цикле. */
;--------------------------------------------------------------------
;char i2c_byte; /* рабочий регистр */
;char tmp;      /* счетчик */

i2c_start
            bcf 	TRIS_SDA          ; SDA - вывод
            bcf 	TRIS_SCL          ; SCL - вывод
  		bsf 	SCL     ; SCL - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
		NOP
		NOP		
	NOP		
	NOP		
  		bsf 	SDA_OUT     ; SDA - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
		NOP
		NOP	
	NOP		
	NOP		
		bcf 	SDA_OUT     ; SDA - 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
		NOP
		NOP		
	NOP		
	NOP		
  		bcf 	SCL    	; SCL - 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP		
	NOP		
	RETURN 
;--------------------------------------------------------------------
i2c_stop
		bcf SDA_OUT     ; SDA - 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
		NOP
		NOP
	NOP		
	NOP		
  		bsf SCL     ; SCL - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
		NOP
		NOP
	NOP		
	NOP	
  		bsf SDA_OUT     ; SDA - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP		
	NOP		
	RETURN 
;--------------------------------------------------------------------
i2c_write
			movlw 	0x08
            movwf 	_tmp
            bcf 	TRIS_SDA          ; SDA - вывод
            bcf 	TRIS_SCL          ; SCL - вывод
  			bcf 	SCL               ; SCL - 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		
send_bit  
  			bsf 	SDA_OUT     		; SDA - 1 выводим 1 на SDA
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP	
            btfss 	_i2c_byte, 7    ; бит данных - 1 ?
 			bcf 	SDA_OUT          	; нет - выводим 0 на SDA
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		
  			bsf 	SCL     		; SCL - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		
            rlcf 	_i2c_byte, F    ; сдвигаем влево байт данных

        	bcf 	SCL          	; SCL - 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP			
            decfsz 	_tmp, F        	; конец цикла ?
            goto 	send_bit        ; нет - переход
                       
         	bsf 	SDA_OUT          	; осв. SDA SDA - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		
  			bsf 	SCL     		; SCL - 1, получаем ACK-бит и игнорируем его (!)
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		         
  			bcf 	SCL    			; SCL - 0 
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	RETURN 

;--------------------------------------------------------------------
i2c_read
            movlw 	0x08
            movwf 	_tmp
            bsf 	TRIS_SDA        ; SDA - на ввод
           	bcf 	TRIS_SCL        ; SCL - вывод
       		bcf 	SCL          	; SCL - на 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		

read_bit
			rlcf 	_i2c_byte, F    ; сдвигаем байт влево
  			bsf 	SCL     		; SCL - 1
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP	
            bsf 	_i2c_byte, 0    ; устанавливаем бит в 1 ; -NOP
            btfss 	PORTC,_PC_DS_SDA	;SDA_IN        		; SDA - 1?
            bcf 	_i2c_byte, 0    ; нет - устанавливаем бит в 0

  			bcf 	SCL    			; SCL - 0
#if CLOCK==58982400
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
#endif
	NOP
	NOP		
		NOP
		NOP		
            decfsz 	_tmp, F        	; конец цикла ?
            goto 	read_bit        ; нет - переход
            bcf 	TRIS_SDA          ; SDA - вывод
	RETURN 

#if 0
; Generates an I2C start condition.
;--------------------------------------------------------------------
I2CStart:
    bcf     PIR1,SSP1IF          ; Clear SSP interrupt flag
    bsf     SSP1CON2,SEN         ; Generate Start condition
bstart_wait
    btfss   PIR1,SSP1IF          ; Check if operation completed
    bra     bstart_wait         ; If not, keep checking
	RETURN

;                banksel SSPCON2
                bsf     SSP1CON2,SEN     ; Generate START condition
I2CStart1:
                btfsc   SSP1CON2,SEN     ; And wait for it to complete
                BRA	I2CStart1
;				btfss PIR1,SSPIF		; Wait for SSPIF interrup
;		                BRA	I2CStart1
;				bcf PIR1,SSPIF			;
                return

; Generates an I2C restart condition.

;--------------------------------------------------------------------
I2CRestart:
;                banksel SSPCON2
                bsf     SSP1CON2,RSEN    ; Generate RESTART condition
I2CRestart1:
                btfsc   SSP1CON2,RSEN    ; And wait for it to complete
                BRA	I2CRestart1
                return

; Generates an I2C stop condition.
                
;--------------------------------------------------------------------
I2CStop:
    bcf     PIR1,SSP1IF          ; Clear SSP interrupt flag
    bsf     SSP1CON2,PEN         ; Generate Stop condition
bstop_wait
    btfss   PIR1,SSP1IF          ; Check if operation completed
    bra     bstop_wait          ; If not, keep checking

    return
;                banksel SSP1CON2
                bsf     SSP1CON2,PEN     ; Generate STOP condition
I2CStop1:
                btfsc   SSP1CON2,PEN     ; And wait for it to complete
                BRA	I2CStop1
;				btfss PIR1,SSPIF		; Wait for SSPIF interrup
;				BRA	I2CStop1			;
;				bcf PIR1,SSPIF			;
                return

; Transmits the byte in W to the I2C bus.
 
I2CWrite:
;                banksel SSPBUF
                movwf   SSP1BUF          ; Initiate I2C write
                banksel SSPSTAT
I2CWrite1:
                btfsc   SSP1STAT,R_W     ; And wait for completion
                BRA	I2CWrite1
                return

; Recieves a byte from the I2C and returns its value.

I2CRead:
;                banksel SSPCON2
                bsf     SSP1CON2,RCEN    ; Initiate I2C read
I2CRead1:
                btfsc   SSP1CON2,RCEN    ; And wait for completion
                BRA	I2CRead1
;                banksel SSPBUF
                movf    SSP1BUF,W        ; Then read the data value
                return

; Sends an I2C ACK signal to the slave device.

I2CAck:
;                banksel SSPCON2
                bcf     SSP1CON2,ACKDT   ; Send acknowledgement
                bsf     SSP1CON2,ACKEN
                goto    I2CWait

; Sends an I2C NAK signal to the slave device.

I2CNak:
;                banksel SSPCON2
                bsf     SSP1CON2,ACKDT   ; Send negative acknowledgement
                bsf     SSP1CON2,ACKEN                

; Waits for the current I2C action to complete.
               
I2CWait:
;                banksel SSPSTAT
I2CWait1:
                btfsc   SSP1STAT,R_W     ; Wait for any transmission to finish
                BRA	I2CWait1
;                banksel SSPCON2
DoI2CWait:
	      	movf    SSP1CON2,W       ; Get a copy of the status flags
                andlw   b'00011111'     ; And mask out non-status bits
DoI2CWait1:
                BTFSS	STATUS,Z
                BRA     DoI2CWait1       ; And repeat until all I/O is done
                return
#endif

