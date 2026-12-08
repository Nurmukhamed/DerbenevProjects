;I2C Routines
;***************************
DELAY_CYCLE1	.MACRO
	PUSH	R2
	MOV	R2,#10
	DJNZ	R2,$
	POP	R2
		.ENDM
;***************************
DELAY_CYCLE2	.MACRO
	PUSH	R2
	MOV	R2,#15
	DJNZ	R2,$
	POP	R2
		.ENDM
;***************************
SEND_PAGE_I2C:
;24LC16B Only !
;R0 - data pointer
;R1 - data length to send
;R2 - block 0..15
;R3 - page  0..15
	MOV	A,R3
	MOV	B,#16
	MUL	AB
	MOV	R3,A		;вычисляем смещение в блоке по номеру страницы
	MOV	I2C_COMFLAGS,#0
	CLR	C
	SETB	SDA		;освобождение шины и проверка
	SETB	SCL
	NOP
	NOP
	ORL	C,/SDA
	ORL	C,/SCL
	MOV	I2C_FAULT,C
	JC	SEND_PAGE_I2C1	;exit
	CALL	SEND_START

	MOV	A,R2		;подготовка контрольного слова
	RL	A
	ANL	A,#0AEH
	ORL	A,#0A0H		;it will be write
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,SEND_PAGE_I2C1	;exit

	
	MOV	A,R3		;теперь передача адреса в блоке
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,SEND_PAGE_I2C1	;exit

SEND_PAGE_I2C2:
	MOV	A,@R0
	CALL	SEND_A_I2C	;теперь записываем данные
	JB	I2C_NO_ACK,SEND_PAGE_I2C1	;exit
	INC	R0
	DJNZ	R1,SEND_PAGE_I2C2
	CLR	C
SEND_PAGE_I2C1:
	CALL	SEND_STOP
	RET
;***************************
;чтение данных в @R0 из EEPROM, адрес(блок-3 LSb)(R2), по адресу (R3)
;число байт для чтения - R1
;сбойный выход - C=1
READ_DATA_I2C:
	MOV	I2C_COMFLAGS,#0
	CLR	C
	SETB	SDA		;освобождение шины и проверка
	SETB	SCL
	NOP
	NOP
	ORL	C,/SDA
	ORL	C,/SCL
	MOV	I2C_FAULT,C
	JC	READ_DATA_I2C1	;exit
	CALL	SEND_START

	MOV	A,R2		;подготовка контрольного слова
	RL	A
	ANL	A,#0AEH
	ORL	A,#0A0H		;it will be write
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,READ_DATA_I2C1	;exit

	MOV	A,R3		;теперь передача адреса в блоке
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,READ_DATA_I2C1	;exit

	CALL	SEND_START	;и снова старт

	MOV	A,R2		;подготовка контрольного слова
	RL	A
	ANL	A,#0AFH
	ORL	A,#0A1H		;will read
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,READ_DATA_I2C1	;exit

READ_DATA_I2C2:
	CALL	READ_A_I2C
	MOV	@R0,A
	INC	R0
	DJNZ	R1,READ_DATA_I2C2
	CLR	C
READ_DATA_I2C1:
	CALL	SEND_STOP
	RET
;***************************
;передача байта(A) в EEPROM, адрес(блок-3 LSb)(R2), по адресу (R3)
;сбойный выход - C=1
SEND_BYTE_I2C:
	MOV	I2C_COMFLAGS,#0
	CLR	C
	SETB	SDA		;освобождение шины и проверка
	SETB	SCL
	NOP
	NOP
	ORL	C,/SDA
	ORL	C,/SCL
	MOV	I2C_FAULT,C
	JC	SEND_BYTE_I2C1	;exit
	CALL	SEND_START

	MOV	B,A
	MOV	A,R2		;подготовка контрольного слова
	RL	A
	ANL	A,#0AEH
	ORL	A,#0A0H		;it will be write
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,SEND_BYTE_I2C1	;exit

	MOV	A,R3		;теперь передача адреса в блоке
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,SEND_BYTE_I2C1	;exit

	MOV	A,B
	CALL	SEND_A_I2C	;теперь записываем данные
	JB	I2C_NO_ACK,SEND_BYTE_I2C1	;exit
	CLR	C
SEND_BYTE_I2C1:
	CALL	SEND_STOP
	RET
;***************************
;чтение байта(A) из EEPROM, адрес(блок-3 LSb)(R2), по адресу (R3)
;сбойный выход - C=1
READ_BYTE_I2C:
	MOV	R1,#1		;читаем один байт
	MOV	I2C_COMFLAGS,#0
	CLR	C
	SETB	SDA		;освобождение шины и проверка
	SETB	SCL
	NOP
	NOP
	ORL	C,/SDA
	ORL	C,/SCL
	MOV	I2C_FAULT,C
	JC	READ_BYTE_I2C1	;exit
	CALL	SEND_START

	MOV	A,R2		;подготовка контрольного слова
	RL	A
	ANL	A,#0AEH
	ORL	A,#0A0H		;it will be write
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,READ_BYTE_I2C1	;exit

	MOV	A,R3		;теперь передача адреса в блоке
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,READ_BYTE_I2C1	;exit

	CALL	SEND_START	;и снова старт

	MOV	A,R2		;подготовка контрольного слова
	RL	A
	ANL	A,#0AFH
	ORL	A,#0A1H		;will read
	CALL	SEND_A_I2C
	JB	I2C_NO_ACK,READ_BYTE_I2C1	;exit

	CALL	READ_A_I2C
	CLR	C
READ_BYTE_I2C1:
	CALL	SEND_STOP
	RET
;***************************
SEND_START:
	SETB	SDA
	NOP
	NOP
	SETB	SCL
	DELAY_CYCLE1
	CLR	SDA
	DELAY_CYCLE1
	CLR	SCL
	RET
;***************************
SEND_STOP:
	CLR	SDA
	NOP
	NOP
	SETB	SCL
	DELAY_CYCLE1
	SETB	SDA
	DELAY_CYCLE1
	RET
;***************************
SEND_A_I2C:
	MOV	R6,#8		;bit counter
SEND_A_I2C2:
	RLC	A
	MOV	SDA,C
	NOP
	NOP
	SETB	SCL
	DELAY_CYCLE1
	CLR	SCL
	DELAY_CYCLE1
	DJNZ	R6,SEND_A_I2C2
	SETB	SDA		;освобождаем шину для принятия ACK
	NOP
	NOP
	SETB	SCL
	DELAY_CYCLE2
	MOV	C,SDA
	MOV	I2C_NO_ACK,C
	CLR	SCL
	DELAY_CYCLE1
	RET
;***************************
READ_A_I2C:
	MOV	R6,#8		;bit counter
READ_A_I2C2:
	SETB	SCL
	DELAY_CYCLE1
	MOV	C,SDA
	RLC	A
	NOP
	NOP
	CLR	SCL
	DELAY_CYCLE1
	DJNZ	R6,READ_A_I2C2

	PUSH	A
	MOV	A,R1		;последний ли считанный байт?
	CJNE	A,#1,READ_A_I2C3
	SETB	SDA		;освобождаем шину для выдачи NO_ACK
	JMP	READ_A_I2C4
READ_A_I2C3:
	CLR	SDA		;выдача ACK
READ_A_I2C4:
	NOP
	NOP
	SETB	SCL
	POP	A
	DELAY_CYCLE1
	CLR	SCL
	DELAY_CYCLE2
	SETB	SDA
	NOP
	RET
;***************************
