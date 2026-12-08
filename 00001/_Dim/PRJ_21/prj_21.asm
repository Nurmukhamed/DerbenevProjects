;**************************************
;*** Vsyakaya Phygnya *****************
;**************************************

;.GLOBALS ON
.INCLUDE prj_1.h

;вектор рестарта (Power On)

	ORG	0
	JMP	START

.INCLUDE intvect1.asm

;**************************************
;***************************************
DISP_PRINT	.MACRO	MESSAGE, POSITION
	MOV	DPTR,#MESSAGE
	INC	DPS
	MOV	DPTR,#POSITION
	INC	DPS
	CALL	DISP_DIRECT
	.ENDM

;***************************************
;** декремент DPTR **
DEC_DPTR .MACRO
	MOV	A,DPL
	CLR	C
	SUBB	A,#1
	MOV	DPL,A
	JNC	$+4
	DEC	DPH
	.ENDM

;***************************************
;***************************************
	ORG	100H

START:
	MOV	SP,#80H 	;стек - в старшей половине РПД
	CALL	DELAY_200
	CALL	DELAY_200
	MOV	BRIGHT,#5
	CALL	DISP_BRIGHT
	CALL	INIT_PON	;начальная инициализация power-on
	CALL	DISP_BRIGHT

	DISP_PRINT	MSG_HELLO,MLED0

	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200



	MOV	REFRESH_L,#CT0_ITEM_high_L	
	MOV	REFRESH_H,#CT0_ITEM_high_H	;high частота С/Т0
	CALL	SET_CT0
	SETB	ET0				;разр. прерывания от CT0
	SETB	EA
	MOV	TIME1,#5			;будем ждать 5 с.
	CALL	BLINK_ON
	CALL	WAIT_TO_0
	MOV	REFRESH_L,#CT0_ITEM_2400_L	;нормальная частота С/Т0
	MOV	REFRESH_H,#CT0_ITEM_2400_H	;нормальная частота С/Т0
	CALL	BLINK_OFF
	MOV	TIME2,#20		;блокируем клавматуру на 20 ед. времени


MAIN_1:
	CALL	MESSAGES
	MOV	A,SPEED_R
	CJNE	A,#MIN_RECEIVE_ITEM,MAIN_11
	JMP	AUTOBAUD_DETECT
MAIN_11:
	CALL	SET_COM0
	CALL	SET_COM1
	CALL	EI_UART

	CLR	REN

MAIN_LOOP:
	CALL	EN_KEY_INT

	CALL	POC_DCD
	CALL	POC_OUT

	MOV	DPTR,#T_KEY_MODE
        CALL	CASE_OF_KEY
	JMP	MAIN_LOOP
;*****************************************
.INCLUDE k_modes2.asm
;*****************************************
.INCLUDE adetect1.asm
;*****************************************
.INCLUDE disp_sr1.asm
;*****************************************
.INCLUDE numerix1.asm
;*****************************************
.INCLUDE poc_dcd2.asm
;*****************************************
.INCLUDE poc_out1.asm
;*****************************************
MESSAGES:
	DISP_PRINT	MSG_RDYR,MLED0

	MOV	B,SPEED_R
	MOV	DPTR,#R_DISP_SPEED
	CALL	CASE1X
	INC	DPS
	MOV	DPTR,#MLED3
	INC	DPS
	CALL	DISP_DIRECT

	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200

	DISP_PRINT	MSG_RDYT,MLED0

	MOV	B,SPEED_T
	MOV	DPTR,#T_DISP_SPEED
	CALL	CASE1X
	INC	DPS
	MOV	DPTR,#MLED3
	INC	DPS
	CALL	DISP_DIRECT

	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200

	DISP_PRINT	MSG_RDY1,MLED0

;	MOV	DPTR,#MSG_TO_PC1
;	CALL	EI_UART
;	CALL	SEND_MESSAGE
	RET
;***************************************
SEND_R0_PC:
	DISP_PRINT	MSG_SEND,MLED0

	MOV	DPL,POINTER0+1
	MOV	DPH,POINTER0
	INC	DPS
	MOV	DPTR,#TOP_R0
	INC	DPS

	CALL	SEND_XDATA_PC

	MOV	DPTR,#STACK_R0
	MOV	DPL1,POINTER0+1
	MOV	DPH1,POINTER0

	CALL	SEND_XDATA_PC

	DISP_PRINT	MSG_RDY1,MLED0

	PUSH	R4
	PUSH	R5
	RET
;***************************************
SEND_R1_PC:
	DISP_PRINT	MSG_SEND,MLED0

	MOV	DPL,POINTER1+1
	MOV	DPH,POINTER1
	INC	DPS
	MOV	DPTR,#TOP_R1
	INC	DPS

	CALL	SEND_XDATA_PC

	MOV	DPTR,#STACK_R1
	MOV	DPL1,POINTER1+1
	MOV	DPH1,POINTER1

	CALL	SEND_XDATA_PC

	DISP_PRINT	MSG_RDY1,MLED0

	PUSH	R4
	PUSH	R5
	RET
;***************************************
RET_TO_MAIN:
;сохраняем данные в EEPROM...
	MOV	R0,#BUFFER2
	MOV	@R0,BRIGHT
	INC	R0
	MOV	@R0,SPEED_R
	INC	R0
	MOV	@R0,SPEED_T
	INC	R0
	MOV	@R0,DISP_TYPE
	INC	R0
	MOV	@R0,POINTER0
	INC	R0
	MOV	@R0,POINTER0+1
	INC	R0
	MOV	@R0,POINTER1
	INC	R0
	MOV	@R0,POINTER1+1
	INC	R0
	MOV	@R0,POINTER_I2C
	INC	R0
	MOV	@R0,POINTER_I2C+1

	MOV	R0,#BUFFER2	;data pointer
	MOV	R1,#10		;byte counter
	MOV	R2,#DATA_BLOCK1	;block EEPROM
	MOV	R3,#PAGE1	;page - 0..15
	CALL	SEND_PAGE_I2C	;store

	JMP	MAIN_1
;***************************************
;** результат вызова этой процедуры -
;** переход(!) по адресу соотв. нажатой клавише
;** или возврат. Код нажатой клавиши - KEYCODE,
;** для вычисления адреса перехода используется
;** таблица по адресу DPTR
CASE_OF_KEY:
	MOV	A,KEYCODE
	JZ	CASE_OF_KEY1	;возврат если не было нажатия клавиш
	CALL	BLINK_OFF	;turn off blinking if has been...
	MOV	B,A
	CALL	CASE12          ;получаем адрес перехода [(R3)(R2)]
	JNC	CASE_OF_KEY2
	MOV	KEYCODE,#0
	CALL	DELAY_200
	CALL	EN_KEY_INT	;разрешение внешних прерываний 
	SJMP	CASE_OF_KEY1
CASE_OF_KEY2:
	MOV	KEYCODE,#0
	POP	R5              ;эквивалент перехода из вызвавшего модуля
	POP	R4		;по адресу [(R3)(R2)]
	PUSH	R2		;адрес возврата в вызвавший модуль сохраняется
	PUSH	R3		;в [(R5)(R4)]
CASE_OF_KEY1:
	RET			;
;***************************************
CHANGE_UP:
;** процедура изменяет (+1) содержимое
;** регистра @R0, верхний предел - R7,
;** нижний - R6; возврат - jmp по адресу
;** [(R5)(R4)].
	MOV	A,@R0
	CJNE	A,R7,CHANGE_UP1
	JMP	CHANGE_UP2
CHANGE_UP1:
	INC	@R0
CHANGE_UP2:
	PUSH	R4
	PUSH	R5
	RET
;***************************************
CHANGE_DN:
;** процедура изменяет (-1) содержимое
;** регистра @R0, верхний предел - R7,
;** нижний - R6; возврат - jmp по адресу
;** [(R5)(R4)].
	MOV	A,@R0
	CJNE	A,R6,CHANGE_DN1
	JMP	CHANGE_DN2
CHANGE_DN1:
	DEC	@R0
CHANGE_DN2:
	PUSH	R4		;переход по адресу[(R5)(R4)] !
	PUSH	R5
	RET
;***************************************
SET_COM1:
;** настройка посл. порта 1 ***********
;** SPEED_R - значение скорости  ******
;** обмена <.....>, в любом          **
;** другом случае - 9600; кварц - *****
;** XX.XX МГц; генератор - С/Т1 *******

	MOV	A,SPEED_R
;	CJNE	A,#MIN_RECEIVE_ITEM,SET_COM12
;	RET
;SET_COM12:
	ANL	CKCON,#0EFH	;clr T1M
	CLR	C
	SUBB	A,#4
	JC	SET_COM13
	ORL	CKCON,#10H	;set T1M
SET_COM13:
	CLR	TR1		;stop timer1
	CLR	REN_1
	MOV	DPTR,#T_SPEED_R  ;указываем на таблицу соответствий
	MOV	B,SPEED_R
	CALL	CASE11  	;усл. скоростей и значений TH1
	JNC	SET_COM11
	MOV	A,#S9600	;если не найден запрашиваемый коэффициент,
	MOV	SPEED_R,#8	;то устанавливаем S9600
SET_COM11:
	ANL	TMOD,#0FH	;timer1 in mode 2
	ORL	TMOD,#20H
	MOV	TH1,A
	MOV	TL1,A
	MOV	SCON1,#50H	;com - mode 1, enable receive
	SETB	TR1		;пуск таймера 1
	RET
;***************************************
SET_COM0:
;** настройка порта 0: RxD0 <- C/T1 ***
;** TxD0 <- C/T2, SPEED_T - усл. значение
;** скорости передачи (T_SPEED_T) ******
;** !! tune transmitter only !
	PUSH	DPH
	PUSH	DPL
	CLR	TR2             ;stop timer 2
	CLR	REN
	SETB	TCLK		;T/C2 - генератор скорости передачи Tx0
	CLR	RCLK
	MOV	DPTR,#T_SPEED_T
	MOV	B,SPEED_T
	CALL	CASE12  	;в R2, R3  - SL...,SH...
	JNC	SET_COM01	;если значения не найдены,
	MOV	B,#5		;то speed=9600
	CALL	CASE12
SET_COM01:
	MOV	RCAP2L,R2
	MOV	RCAP2H,R3
	MOV	TL2,R2
	MOV	TH2,R3
	MOV	SCON,#50H	;com - mode 1, enable receive
	SETB	TR2		;пуск таймера 2
	POP	DPL
	POP	DPH
	RET
;***************************************
;** поиск в таблице, расположенной по **
;** адресу DPTR в ВПП байта, соотв. ****
;** значению регистра B, 0FFH - признак*
;** конца таблицы, если байт не найден *
;** устанавливается флаг С (перенос) ***

CASE11:
	CLR	A
	MOVC	A,@A+DPTR
	CJNE	A,#0FFH,CASE111
	SETB	C		;установка переноса - байт не найден
	RET
CASE111:
	INC	DPTR
	INC	DPTR		;указываем на следующий элемент таблицы
	CJNE	A,B,CASE11
	DEC_DPTR		;декремент DPTR - возврат к пред. значеннию
	CLR	A
	MOVC	A,@A+DPTR
	CLR	C		;сброс переноса - байт найден
	RET
;***************************************
;** поиск в таблице, расположенной по **
;** адресу DPTR в ВПП 2-х байт, соотв. *
;** значению регистра B, 0FFH - признак*
;** конца таблицы, если слово не найдено
;** устанавливается флаг С (перенос) ***

;!! В таблице по младшему адресу распо-
;!! лагается старший байт слова, затем
;!! - по старшему адресу - младший байт!

CASE12:
	CLR	A
	MOVC	A,@A+DPTR
	CJNE	A,#0FFH,CASE121
	SETB	C		;установка переноса - байт не найден
	RET
CASE121:
	INC	DPTR
	INC	DPTR		;указываем на следующий элемент таблицы
	INC	DPTR
	CJNE	A,B,CASE12
	DEC_DPTR
	DEC_DPTR		;декремент DPTR - возврат к пред. значеннию
	CLR	A
	MOVC	A,@A+DPTR
	MOV	R3,A            ;high byte
	CLR	A
	INC	A
	MOVC	A,@A+DPTR       
	MOV	R2,A            ;low byte
	CLR	C		;сброс переноса - байт найден
	RET
;***************************************
;** поиск в таблице, расположенной по **
;** адресу DPTR в ВПП адреса, соотв. ***
;** значению регистра B, 0H - признак  *
;** конца таблицы, если адрес не найден, 
;** устанавливается флаг С (перенос) ***
;** в итоге искомый адрес -> DPTR
CASE1X:
	CLR	A
	MOVC	A,@A+DPTR
	JNZ	CASE1X1
	SETB	C		;установка переноса - байт не найден
	RET
CASE1X1:
	INC	DPTR
	CJNE	A,B,CASE1X
	CLR	C		;сброс переноса - байт найден
	RET
;***************************************
SET_CT0:
;** установка режима СТ0 и загрузка его
;** значением REFRESH
;** переполнение счетчика будет 
;** пропорционально REFRESH !
	CLR	TR0             ;стоп С/Т0
	ANL	TMOD,#F0H
	ORL	TMOD,#01H
	MOV	TL0,REFRESH_L
	MOV	TH0,REFRESH_H	;загрузка таймера 0 перезагружаемой константой
	SETB	PT0		;установка высшего приоритета для С/Т0
	SETB	TR0		;старт С/Т0
	RET
;***************************************
;** "Power-On" инициализация регистров
INIT_PON:
	CLR	A
	MOV	R0,#0
INIT_PON1:
	MOV	@R0,A
	INC	R0
	CJNE	R0,#7FH,INIT_PON1	;memory clear
	MOV	KEYCODE,A

	MOV	DPS,A
	MOV	IE,A
	MOV	IP,A
	MOV	EIE,A
	MOV	EIP,A
	MOV	TMOD,A
	INC	A
	MOV	CNT0,A
	MOV	CNT1,A
	MOV	CNT2,A
	MOV	CNT3,A

	MOV	CKCON,#02H	;Data Memory Cycle Stretch Value

	ORL	CKCON,#08H	;T0M=1 !!!
	
	SETB	IT0		;устанавливаем эти биты для спецификации
	SETB	IT1		;запросов INT0, INT1 по срезу

	MOV	CNT0_MAX,#2		     ;делители INT timer 0
	MOV	CNT1_MAX,#2
	MOV	CNT2_MAX,#4
	MOV	CNT3_MAX,#10
	MOV	KEY_PRESS_DELAY,#40	;

	MOV	TEMP1,#3	
	MOV	BRIGHT,#5
	MOV	SPEED_T,#7	;was 5		;настройка посл. портов
	MOV	SPEED_R,#10 ;was MIN_RECEIVE_ITEM	;auto baud rate

;устанавливаем указатель на начало
	MOV	DPTR,#STACK_R0
	MOV	POINTER0,DPH	
	MOV	POINTER0+1,DPL
;устанавливаем указатель на начало
	MOV	DPTR,#STACK_R1
	MOV	POINTER1,DPH	
	MOV	POINTER1+1,DPL


;данные from EEPROM...

	MOV	R0,#BUFFER2	;data pointer
	MOV	R1,#10		;byte counter
	MOV	R2,#DATA_BLOCK1	;block EEPROM
	MOV	R3,#PAGE1	;page - 0..15
	MOV	A,R3
	MOV	B,#16
	MUL	AB
	MOV	R3,A		;вычисляем смещение в блоке по номеру страницы
	CALL	READ_DATA_I2C
	JC	INIT_PON2	;ошибка чтения шины I2C
	MOV	R6,#8
	MOV	R0,#BUFFER2
	MOV	DPTR,#MLED0
INIT_PON5:
	MOV	A,@R0
	MOVX	@DPTR,A
	INC	R0
	INC	DPTR
	DJNZ	R6,INIT_PON5
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200

	MOV	R0,#BUFFER2
	MOV	BRIGHT,@R0
	INC	R0
	MOV	SPEED_R,@R0
	INC	R0
	MOV	SPEED_T,@R0
	INC	R0
	MOV	DISP_TYPE,@R0
	INC	R0
	MOV	POINTER0,@R0
	INC	R0
	MOV	POINTER0+1,@R0
	INC	R0
	MOV	POINTER1,@R0
	INC	R0
	MOV	POINTER1+1,@R0
	INC	R0
	MOV	POINTER_I2C,@R0
	INC	R0
	MOV	POINTER_I2C+1,@R0

INIT_PON2:
	JNB	I2C_FAULT,INIT_PON3
	DISP_PRINT	MSG_I2C_FAULT,MLED0
	SJMP	INIT_PON31
INIT_PON3:
	JNB	I2C_NO_ACK,INIT_PON4
	DISP_PRINT	MSG_I2C_NOACK,MLED0
INIT_PON31:
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200
	CALL	DELAY_200

INIT_PON4:

	RET
;***************************************
MOVE_TO_BUFFER_R0:
;запись содержимого аккумулятора в буфер
;параметры стека: STACK_R0, TOP_R0 (EPM)- дно и
;вершина стека(MSB), POINTER0 - первая
;свободная ячейка стека(MSB)
	MOV	DPH,POINTER0
	MOV	DPL,POINTER0+1
	MOVX	@DPTR,A		;записываем A по указателю
	INC	DPS
	MOV	DPTR,#TOP_R0
	MOV	A,POINTER0+1
	CJNE	A,DPL,MOVE_TO_BUFFER_R03
	MOV	A,POINTER0  
	CJNE	A,DPH,MOVE_TO_BUFFER_R03
	MOV	DPTR,#STACK_R0	;указатель равен вершине
	MOV	POINTER0,DPH
	MOV	POINTER0+1,DPL	;устанавливаем указатель на дно стека
	INC	DPS
	JMP	MOVE_TO_BUFFER_R01
MOVE_TO_BUFFER_R03:
	INC	DPS
;инкрементируем POINTER0
	INC	DPTR
	MOV	POINTER0,DPH
	MOV	POINTER0+1,DPL
MOVE_TO_BUFFER_R01:
	RET
;***************************************
MOVE_TO_BUFFER_R1:
;запись содержимого аккумулятора в буфер
;параметры стека: STACK_R1, TOP_R1 (EPM)- дно 
;и вершина стека(MSB), POINTER1 - первая
;свободная ячейка стека(MSB)
	MOV	DPH,POINTER1
	MOV	DPL,POINTER1+1
	MOVX	@DPTR,A		;записываем A по указателю
	INC	DPS
	MOV	DPTR,#TOP_R1
	MOV	A,POINTER1+1
	CJNE	A,DPL,MOVE_TO_BUFFER_R13
	MOV	A,POINTER1  
	CJNE	A,DPH,MOVE_TO_BUFFER_R13
	MOV	DPTR,#STACK_R1	;указатель равен вершине
	MOV	POINTER1,DPH
	MOV	POINTER1+1,DPL	;устанавливаем указатель на дно стека
	INC	DPS
	JMP	MOVE_TO_BUFFER_R11
MOVE_TO_BUFFER_R13:
	INC	DPS
;инкрементируем POINTER1
	INC	DPTR
	MOV	POINTER1,DPH
	MOV	POINTER1+1,DPL
MOVE_TO_BUFFER_R11:
	RET
;***************************************
DELAY_200:
	PUSH	R6
	PUSH	R7
	MOV	A,#200
DELAY_A:
	MOV	R6,A
DELAY_A1:
	DJNZ	R6,DELAY_1MS
	POP	R7
	POP	R6
	RET
DELAY_1MS:
	MOV	R7,#240
DELAY_1MS1:
	MUL	AB
	MUL	AB
	MUL	AB
	DJNZ	R7,DELAY_1MS1
	JMP	DELAY_A1
;***************************************
; ожидание обнуления TIME1
WAIT_TO_0:
	MOV	DPTR,#MLED0
	MOV	A,TIME1
	MOVX	@DPTR,A
	CJNE	A,#0,WAIT_TO_0
	RET
;***************************************
EN_KEY_INT:
	SETB	EX3
	SETB	EX5
	SETB	EX1
	SETB	EX0	;разрешение внешних прерываний 0, 1, 3, 5
	SETB	EA
	RET
;***************************************
DI_UART:
	CLR	ES0
	CLR	ES1
	RET
;***************************************
EI_UART:
	SETB	ES0
	SETB	ES1
	SETB	EA
	RET
;***************************************
SEND_MESSAGE:
;** вывод на TxD0 строки символов из памяти программы,
;** начиная с адреса DPTR, конец 
;** строки - 0FFH
;** передача каждого символа сопровождается
;** ожиданием прерывания передатчика (!)
	CLR	A
	MOVC	A,@A+DPTR
	CJNE	A,#0FFH,SEND_MESSAGE2
	JMP	SEND_MESSAGE1	;exit
SEND_MESSAGE2:
	SETB	RESET_BY_TI
	MOV	SBUF,A
	CALL	WAIT_I_TI
	INC	DPTR
	JMP	SEND_MESSAGE
SEND_MESSAGE1:
	RET
;***************************************
;ожидаем сброса флага TI by ISR
WAIT_I_TI:
	JB	FLAGS.2,WAIT_I_TI
	RET	
;***************************************
;ожидаем установки флага TI - устанавливается
;аппаратурно по окончании передачи стоп-бита
WAIT_TI:
	JNB	TI,WAIT_TI
	CLR	TI
	RET
;***************************************
I_COM0:
	PUSH	A
	PUSH	B
	PUSH	DPL
	PUSH	DPH
	PUSH	PSW
	SETB	RS1	;меняем банк регистров
	CLR	ES0
	CLR	ES1
;проверка каким флагом было вызвано прерывание
	JNB	TI,I_COM01
	CLR	TI
	CLR	FLAGS.2
	JMP	I_COM02		;exit
I_COM01:
	CLR	RI
	MOV	A,SBUF
;получен байт в RxD 0
	JNB	DISP_TYPE.2,I_COM0_SEND1
	MOV	SBUF,#" "
	CALL	WAIT_TI
	MOV	SBUF,#"R"
	CALL	WAIT_TI
	MOV	SBUF,#"0"
	CALL	WAIT_TI
	MOV	SBUF,#" "
	CALL	WAIT_TI
	MOV	SBUF,A
	CALL	WAIT_TI
I_COM0_SEND1:
;вывод полученного байта на дисплей
	MOV	DPTR,#MLED2
	CALL	DISP_SYM
	CALL	MOVE_TO_BUFFER_R0
I_COM02:
	POP	PSW	;восстанавливаем банк регистров
	POP	DPH
	POP	DPL
	POP	B
	POP	A
	SETB	ES0
	SETB	ES1
	RETI
;***************************************
I_COM1:
	PUSH	A
	PUSH	B
	PUSH	DPL
	PUSH	DPH
	PUSH	PSW
	SETB	RS0	;меняем банк регистров
	CLR	ES0
	CLR	ES1
;проверка каким флагом было вызвано прерывание
	JNB	TI_1,I_COM11
	CLR	TI_1
	JMP	I_COM12		;exit
I_COM11:
	CLR	RI_1
	MOV	A,SBUF1
;получен байт в RxD 1
	JNB	DISP_TYPE.2,I_COM1_SEND1
	MOV	SBUF,#" "
	CALL	WAIT_TI
	MOV	SBUF,#"R"
	CALL	WAIT_TI
	MOV	SBUF,#"1"
	CALL	WAIT_TI
	MOV	SBUF,#" "
	CALL	WAIT_TI
	MOV	SBUF,A
	CALL	WAIT_TI
I_COM1_SEND1:
;вывод полученного байта на дисплей
	MOV	DPTR,#MLED6
	CALL	DISP_SYM
	CALL	MOVE_TO_BUFFER_R1
I_COM12:
	POP	PSW	;восстанавливаем банк регистров
	POP	DPH
	POP	DPL
	POP	B
	POP	A
	SETB	ES1
	SETB	ES0
	RETI
;***************************************
I_TF0:
;** процедура обслуживания прерывания **
;** от таймера 0 ***********************
	PUSH	A
	PUSH	B
	PUSH	PSW
	PUSH	DPL
	PUSH	DPH
	CLR	TR0		;стоп таймер 0
	MOV	TL0,REFRESH_L
	MOV	TH0,REFRESH_H	;загрузка таймера 0 перезагружаемой константой
	SETB	TR0
;*****************************************
.INCLUDE nrz_dcd2.asm
;*****************************************
	CALL	DEC_TIME2

	DJNZ	CNT0,I_TF01	;делитель 0
	MOV	CNT0,CNT0_MAX	;

	CALL	DEC_TIME3


	DJNZ	CNT1,I_TF01	;делитель 1
	MOV	CNT1,CNT1_MAX


	DJNZ	CNT2,I_TF01
	MOV	CNT2,CNT2_MAX

	CALL	DEC_TIME1

	DJNZ	CNT3,I_TF01
	MOV	CNT3,CNT3_MAX

	CPL	LED1		;индикатор работы

I_TF01:

	POP	DPH
	POP	DPL
	POP	PSW
	POP	B
	POP	A
	RETI
;***************************************
I_TF1:
	MOV	A,SPEED_R
	CJNE	A,#1,I_TF11
	CALL	I_TF11		;int acknowledge
	POP	A
	POP	A
	JMP	AUTOBAUD_DETECT
I_TF11:
	RETI
;***************************************
DEC_TIME3:
;используется для Time_Out
	CLR	A
	CJNE	A,TIME3,DEC_TIME31
	SETB	I2C_TIME_OUT
	SJMP	DEC_TIME32
DEC_TIME31:
	DEC	TIME3
DEC_TIME32:
	RET
;***************************************
DEC_TIME1:
;используется для временных задержек
	CLR	A
	CJNE	A,TIME1,DEC_TIME11
	SJMP	DEC_TIME12
DEC_TIME11:
	DEC	TIME1
DEC_TIME12:
	RET
;***************************************
DEC_TIME2:
;** задержка устранения дребезга клавиатуры
	CLR	A
	CJNE	A,TIME2,DEC_TIME22	;обнулен ли счетчик ?
	SJMP	DEC_TIME21
DEC_TIME22:
	MOV	A,P1		;проверяем - нажата ли хоть одна клавиша -
	MOV	B,A		;если да, то счетчик не декрементируем.
	ORL	B,#5FH
	MOV	A,P3
	ORL	A,#0F3H
	ANL	A,B
	INC	A
	JNZ	DEC_TIME21
	DEC	TIME2
DEC_TIME21:
	RET
;***************************************
I_INT0:
	CLR	EX0		;запрет внешнего прерывания 0
	PUSH	PSW
	PUSH	A
	CLR	A
	CJNE	A,TIME2,I_INT01
	MOV	KEYCODE,#1	;key 1 pressed
	MOV	TIME2,KEY_PRESS_DELAY
I_INT01:
	POP	A
	POP	PSW
	RETI
;***************************************
I_INT1:
	CLR	EX1		;запрет внешнего прерывания 1
	PUSH	PSW
	PUSH	A
	CLR	A
	CJNE	A,TIME2,I_INT11
	MOV	KEYCODE,#4	;key 4 pressed
	MOV	TIME2,KEY_PRESS_DELAY
I_INT11:
	POP	A
	POP	PSW
	RETI
;***************************************
I_INT3:
	PUSH	PSW
	PUSH	A
	CLR	EX3		;запрет внешнего прерывания 3
	CLR	A
	ANL	EXIF,#0FH
	CJNE	A,TIME2,I_INT31
	MOV	KEYCODE,#2	;key 2 pressed
	MOV	TIME2,KEY_PRESS_DELAY
I_INT31:
	POP	A
	POP	PSW
	RETI
;***************************************
I_INT5:
	PUSH	PSW
	PUSH	A
	CLR	EX5		;запрет внешнего прерывания 5
	CLR	A
	ANL	EXIF,#0FH
	CJNE	A,TIME2,I_INT51
	MOV	KEYCODE,#3	;key 3 pressed
	MOV	TIME2,KEY_PRESS_DELAY
I_INT51:
	POP	A
	POP	PSW
	RETI
;***************************************
.INCLUDE k_modes2.h
.INCLUDE tables1.h
.INCLUDE mesages1.h
;.INCLUDE i2c_mon1.asm
.INCLUDE i2c_sr1.asm
.INCLUDE comm1.asm




	DB	" Project n1.2, communication controller "

.END
