;***************************************
;** I2C Bus Analyser *******************
;** растактовка приводится для DS80C320, кварц 14,318 МГц
;***************************************
;***************************************
I2C_ANALYSER:

	CALL	I2C_INIT	;настройка оборудования под I2C
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200

	DISP_PRINT	MSG_I2C,MLED0

MAIN_I2C_LOOP:
	CALL	EN_KEY_INT
	JB	I2C_START,I2C_RD_BLOCK
	MOV	DPTR,#T_I2C_MAIN
        CALL	CASE_OF_KEY
	JB	I2C_START,I2C_RD_BLOCK
	JMP	MAIN_I2C_LOOP
;***************************************
RET_TO_MAIN_I2C:

	DISP_PRINT	MSG_I2C,MLED0

	SETB	EX2
	SETB	EX4
	CALL	RES_I2C_TRIGGER
	JMP	MAIN_I2C_LOOP
;***************************************
I2C_RD_BLOCK:
;чтение блока данных на шине + отображение
; + запись в буфер в символьном виде
;(ex. s3Ea5FaC4np)
	ANL	I2C_FLAGS,#30H		;очистка флагового регистра
	CALL	I2C_RD_BYTE
	JNC	I2C_RD_BLOCK0
	JB	I2C_TIME_OUT,I2C_RD_BLOCK3
	JB	I2C_STOP,I2C_RD_BLOCK4
	JB	I2C_START,I2C_RD_BLOCK
I2C_RD_BLOCK0:
;записываем принятый байт в буфер и на дисплей
	CALL	DISP_SCROLL
	CALL	DISP_SCROLL
	MOV	DPTR,#MLED6
	PUSH	DISP_TYPE
	MOV	DISP_TYPE,#1
	CALL	DISP_SYM
	MOV	A,BUFFER1+1
	CALL	WRITE_I2C_BUFF	;записываем в буфер 1-й символ...
	MOV	A,BUFFER1+2
	CALL	WRITE_I2C_BUFF  ;записываем в буфер 2-й символ...
	POP	DISP_TYPE

	CALL	WAIT_FOR_ACK
	JNC	I2C_RD_BLOCK5
	JB	I2C_TIME_OUT,I2C_RD_BLOCK6
	JB	I2C_STOP,I2C_RD_BLOCK7
I2C_RD_BLOCK5:
	MOV	A,#"n"
	JB	I2C_ACK,I2C_RD_BLOCK2
	MOV	A,#"a"
I2C_RD_BLOCK2:
	CALL	WR_DISP_SYM
	JMP     I2C_RD_BLOCK

I2C_RD_BLOCK3:
;Time_Out в считывании байта
	SETB	I2C_BUSY
	MOV	A,#" "
	CALL	WR_DISP_SYM
	CALL	RES_I2C_TRIGGER
	JMP	I2C_RD_BLOCK1
I2C_RD_BLOCK4:
;принят стоп в считывании байта
	CLR	I2C_BUSY
	JMP	I2C_RD_BLOCK1
I2C_RD_BLOCK6:
;Time_Out в ожидании Acknowledge
	JNB	I2C_ACK,I2C_RD_BLOCK61
	MOV	A,#"a"
	CALL	WR_DISP_SYM
I2C_RD_BLOCK61:
	MOV	A,#" "
	CALL	WR_DISP_SYM
	SETB	I2C_BUSY
	JMP	I2C_RD_BLOCK1
I2C_RD_BLOCK7:
;принят стоп в ожидании Acknowledge
	JNB	I2C_ACK,I2C_RD_BLOCK71
	MOV	A,#"a"
	CALL	WR_DISP_SYM
I2C_RD_BLOCK71:
	MOV	A,#"p"
	CALL	WR_DISP_SYM
	CLR	I2C_BUSY
;	JMP	I2C_RD_BLOCK1
I2C_RD_BLOCK1:
;	CALL    RES_I2C_TRIGGER
	JMP	MAIN_I2C_LOOP

WR_DISP_SYM:
	CALL	DISP_SCROLL
	MOV	DPTR,#MLED6
	PUSH	DISP_TYPE
	MOV	DISP_TYPE,#0
	CALL	DISP_SYM
	CALL	WRITE_I2C_BUFF
	POP	DISP_TYPE
	RET
;***************************************
WAIT_FOR_ACK:
	CLR	C
	MOV	TIME3,#30	;Time_Out
	CALL	WAIT_SCL_HIGH   ;ожидаем SCL 0->1
	JC	WAIT_FOR_ACK1	;выход
WAIT_FOR_ACK2:
	JB	I2C_ACK,WAIT_FOR_ACK1	;флаг был установлен аппаратным INT
	JNB	SCL,WAIT_FOR_ACK1	;SCL вновь низкий - No Ack.
	JNB	SDA,WAIT_FOR_ACK3	;SDA - низкий - Ack.
	ORL	C,I2C_STOP
	ORL	C,I2C_TIME_OUT
	JNC	WAIT_FOR_ACK2
WAIT_FOR_ACK3:
	SETB	I2C_ACK
WAIT_FOR_ACK1:
	RET
;***************************************
I2C_RD_BYTE:
	MOV	KEYCODE,#0
;	MOV	C,SDA
;	MOV	SDA_HIGH,C	;запись состояния SDA для определения START/STOP
	MOV	TIME3,#30	;Time_Out
	CALL	WAIT_SCL_LOW
	JC	I2C_RD_BYTE1
	MOV	R1,#8
I2C_RD_BYTE2:
	MOV	TIME3,#30	;Time_Out
	CALL	WAIT_SCL_HIGH
	JC	I2C_RD_BYTE1
I2C_RD_BYTE3:
;	MOV	C,SDA
;	MOV	SDA_HIGH,C	;запись состояния SDA для определения START/STOP
	RLC	A
	MOV	TIME3,#30	;Time_Out
	CALL	WAIT_SCL_LOW
	JC	I2C_RD_BYTE1
	DJNZ	R1,I2C_RD_BYTE2
I2C_RD_BYTE1:
	RET
;***************************************
WAIT_SCL_LOW:
;ожидание перехода SCL в низкий уровень,
;выход по Time_Out, проверка на
;условия STOP и START (если да, то выход)
	CLR	C
WAIT_SCL_LOW0:
	JNB	SCL,WAIT_SCL_LOW1
	ORL	C,I2C_STOP
	ORL	C,I2C_START
	ORL	C,I2C_TIME_OUT
	JNC	WAIT_SCL_LOW0
WAIT_SCL_LOW1:
	RET
;***************************************
WAIT_SCL_HIGH:
;ожидание перехода SCL в высокий уровень,
;выход по Time_Out
	CLR	C
WAIT_SCL_HIGH0:
	JB	SCL,WAIT_SCL_HIGH1
	MOV	C,I2C_TIME_OUT
	JNC	WAIT_SCL_HIGH0
WAIT_SCL_HIGH1:
	RET
;***************************************
SEND_I2C_PC:

	DISP_PRINT	MSG_SEND,MLED0

	MOV	DPH,STACK_I2C
	MOV	DPL,STACK_I2C+1
	MOV	DPH1,TOP_I2C
	MOV	DPL1,TOP_I2C+1

	CALL	SEND_XDATA_PC

	DISP_PRINT	MSG_I2C,MLED0

	PUSH	R4
	PUSH	R5
	RET
;***************************************
I2C_VIEW:
;просмотр буфера I2C
;выводится относительное значение POINTER_I2C,
;затем содержимое трех соседних ячеек буфера:
;ex.: 01FE:sC7
	CLR	EX2
	CLR	EX4
	MOV	DPTR,#MLED4
	MOV	A,#":"
	MOVX	@DPTR,A
;вычисляем относительное значение POINTER_I2C,
;результат в симв. HEX виде
;помещается в BUFFER1
I2C_VIEW2:
	MOV	DPH,POINTER_I2C
	MOV	DPL,POINTER_I2C+1
	MOV	DPH1,STACK_I2C
	MOV	DPL1,STACK_I2C+1
	CALL	CALC_REL_POINTER
;выводим значение POINTER_I2C на дисплей
	MOV	DPTR,#MLED0
	MOV	R0,#BUFFER1
	MOV	R1,#4
I2C_VIEW0:
	MOV	A,@R0
	MOVX	@DPTR,A
	INC	DPTR
	INC	R0
	DJNZ	R1,I2C_VIEW0
;вывод в правые три разряда трех соседних ячеек
;буфера: i-1,i,i+1.
	INC	DPS
	MOV	DPTR,#MLED5
	INC	DPS
	MOV	DPH,POINTER_I2C
	MOV	DPL,POINTER_I2C+1
	DEC_DPTR
	MOV	R1,#3
I2C_VIEW1:
	MOVX	A,@DPTR
	INC	DPS
	MOVX	@DPTR,A
	INC	DPTR
	INC	DPS
	INC	DPTR
	DJNZ	R1,I2C_VIEW1

	CALL	EN_KEY_INT
	MOV	R0,#POINTER_I2C
	MOV	R7,#TOP_I2C
	MOV	R6,#STACK_I2C
	MOV	DPTR,#T_I2C_VIEW
	CALL	CASE_OF_KEY
	JMP	I2C_VIEW2
;***************************************
RES_POINTER_I2C:
	MOV	POINTER_I2C,STACK_I2C
	MOV	POINTER_I2C+1,STACK_I2C+1
	PUSH	R4
	PUSH	R5
	RET
;***************************************
WRITE_I2C_BUFF:
;запись содержимого аккумулятора в стек I2C 
;параметры стека: STK_I2C, TOP_I2C - дно и
;вершина стека(MSB), POINTER_I2C - первая
;свободная ячейка стека(MSB)
	JB	I2C_STACK_FULL,WRITE_I2C_BUFF1	;при заполнении буфера 
						;игнорируем запись
	MOV	R0,#POINTER_I2C
	MOV	DPH,@R0
	INC	R0
	MOV	DPL,@R0
	MOVX	@DPTR,A
	DEC	R0
	MOV	A,@R0				;R0 сейчас указывает на MSB
	CJNE	A,TOP_I2C  ,WRITE_I2C_BUFF2	;POINTER_I2C - сравниваем 
	INC	R0				;указатель с вершиной стека
	MOV	A,@R0				;теперь R0 указывает на LSB
	CJNE	A,TOP_I2C+1,WRITE_I2C_BUFF2
	SETB	I2C_STACK_FULL
	SJMP	WRITE_I2C_BUFF1
WRITE_I2C_BUFF2:
;инкрементируем POINTER_I2C
	INC	DPTR
	MOV	POINTER_I2C,DPH
	MOV	POINTER_I2C+1,DPL
WRITE_I2C_BUFF1:
	RET
;***************************************
I2C_INIT:

	CLR	EX2
	CLR	EX4

	MOV	KEY_PRESS_DELAY,#30

	DISP_PRINT	MSG_HELLO,MLED0

	CALL	DELAY_200

	ORL	CKCON,#08H
;определяем область буфера I2C
	MOV	STACK_I2C+1,#0
	MOV	STACK_I2C,#0
	MOV	TOP_I2C+1,#0FFH
	MOV	TOP_I2C,#02H
;устанавливаем указатель на начало
	MOV	POINTER_I2C,STACK_I2C	
	MOV	POINTER_I2C+1,STACK_I2C+1

	MOV	KEYCODE,#0
	CALL	RES_I2C_TRIGGER

	CALL	CLEAR_BUFFER_I2C

	SETB	SDA
	SETB	SCL

	MOV	I2C_FLAGS,#0
	SETB	I2C_BUSY

	CALL	DELAY_200

	ANL     EXIF,#0FH
	SETB	EX2
	SETB	EX4
	RET
;***************************************
RES_I2C_TRIGGER:
;сбрасываем выходы I2C триггера 
	CLR	SCL
	CALL	DELAY_200
	SETB	SCL
	RET
;***************************************
CLEAR_BUFFER_I2C:
;заполняем стек I2C символом "-"
	MOV	DPH,TOP_I2C
	MOV	DPL,TOP_I2C+1
	MOV	DPH1,STACK_I2C
	MOV	DPL1,STACK_I2C+1
	CALL	SUB_DPTR		;DPTR=DPTR-DPTR1
CLEAR_BUFFER_I2C1:
	MOV	A,#"-"
	INC	DPS
	MOVX	@DPTR,A
	INC	DPTR
	INC	DPS
	DEC_DPTR
	MOV	A,DPL
	ORL	A,DPH
	JNZ	CLEAR_BUFFER_I2C1
	RET
;***************************************
I_INT4:
;условие START
	PUSH	PSW
	PUSH	A
	PUSH	DPH
	PUSH	DPL
;	CLR	EX4
	ANL	EXIF,#0FH		;обнуляем флаги внешних прерываний
	JB	I2C_WA,I_INT41
	SETB	I2C_START
	MOV	A,#"s"
	CALL	WR_DISP_SYM
I_INT41:
	SETB	I2C_ACK
	POP	DPL
	POP	DPH
	POP	A
	POP	PSW
	RETI
;***************************************
I_INT2:
;условие STOP
	PUSH	PSW
	PUSH	A
	PUSH	DPH
	PUSH	DPL
;	CLR	EX2
	ANL	EXIF,#0FH		;обнуляем флаги внешних прерываний
	SETB	I2C_STOP
	MOV	A,#"p"
	CALL	WR_DISP_SYM
	POP	DPL
	POP	DPH
	POP	A
	POP	PSW
	RETI
;***************************************
T_I2C_MAIN:
;таблица переходов из MAIN_I2C
 	DB	1
	DW	I2C_VIEW
	DB	2
	DW	I2C_ANALYSER
	DB	3
	DW	SEND_I2C_PC
	DB	4
	DW	START
	DB	0FFH
;***************************************
T_I2C_VIEW:
;таблица для просмотрщика буфера I2C
	DB	1
	DW	RES_POINTER_I2C
	DB	2
	DW	INC_POINTER
	DB	3
	DW	DEC_POINTER
	DB	4
	DW	RET_TO_MAIN_I2C
	DB	0FFH
;***************************************
MSG_I2C:
	DB	"I2C_Read"
	DB	0FFH
;***************************************
MSG_SEND:
	DB	"SENDING "
	DB	0FFH
;***************************************
