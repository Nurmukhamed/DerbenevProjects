;** сюда попадаем по первому нажатию "*"
;** клавиши "<" и ">" меняют (BRIGHT)
KEY_MODE1:
	CALL	DI_UART		;запрет прерываний UARTs
	CALL	DELAY_200
	MOV	DPTR,#FLED7
	CALL	FLASH
	MOV	DPTR,#MSG_MODE1
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
	CALL	DISP_DIRECT
MODE1_LOOP:
	CALL	DISP_BRIGHT
;** отображение (BRIGHT)
	MOV	R1,#BUFFER1
	MOV	A,BRIGHT
	CALL	NUM_CONVERT
	MOV	DPTR,#MLED7
	MOV	A,BUFFER1+2
	MOVX	@DPTR,A
	CALL	EN_KEY_INT
	MOV	DPTR,#T_KEY_MODE1
	MOV	R0,#BRIGHT	;будем менять @R0
	MOV	R7,#06H		;устанавливаем пределы изменения @R0
	MOV	R6,#00H
	CALL	CASE_OF_KEY
	JMP	MODE1_LOOP
	
;***************************************
;** сюда попадаем по второму нажатию "*"
;** клавиши "<" и ">" меняют (SPEED_R)
KEY_MODE2:
	CALL	DI_UART		;запрет прерываний UARTs
	CALL	DELAY_200
	MOV	DPTR,#FLED7
	CALL	FLASH
	MOV	DPTR,#MSG_MODE2	;key_press_jumps table
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
	CALL	DISP_DIRECT
MODE2_LOOP:

	MOV	B,SPEED_R
	MOV	DPTR,#R_DISP_SPEED
	CALL	CASE1X
	INC	DPS
	MOV	DPTR,#MLED3
	INC	DPS
	CALL	DISP_DIRECT

	CALL	SET_COM0
	CALL	SET_COM1
	CALL	EN_KEY_INT
	MOV	DPTR,#T_KEY_MODE2
	MOV	R0,#SPEED_R		;будем менять @R0
	MOV	R7,#MAX_RECEIVE_ITEM	;устанавливаем пределы изменения @R0
	MOV	R6,#MIN_RECEIVE_ITEM
	CALL	CASE_OF_KEY
KEY_MODE21:
	JMP	MODE2_LOOP
	
;***************************************
;** сюда попадаем по третьему нажатию "*"
;** клавиши "<" и ">" меняют (SPEED_T)
KEY_MODE3:
	CALL	DI_UART		;запрет прерываний UARTs
	CALL	DELAY_200
	MOV	DPTR,#FLED7
	CALL	FLASH
	MOV	DPTR,#MSG_MODE3
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
	CALL	DISP_DIRECT
MODE3_LOOP:

	MOV	B,SPEED_T
	MOV	DPTR,#T_DISP_SPEED
	CALL	CASE1X
	INC	DPS
	MOV	DPTR,#MLED3
	INC	DPS
	CALL	DISP_DIRECT

	CALL	SET_COM0
	CALL	EN_KEY_INT
	MOV	DPTR,#T_KEY_MODE3
	MOV	R0,#SPEED_T		;будем менять @R0
	MOV	R7,#MAX_TRANSMIT_ITEM	;устанавливаем пределы изменения @R0
	MOV	R6,#MIN_TRANSMIT_ITEM
	CALL	CASE_OF_KEY
KEY_MODE31:
	JMP	MODE3_LOOP

;***************************************
;** сюда попадаем по 4-му нажатию "*"
;** клавиши "<" и ">" меняют (DISP_TYPE)
KEY_MODE4:
	CALL	DI_UART		;запрет прерываний UARTs
	CALL	DELAY_200
;	MOV	A,#80H
;	CALL	FLASH
	MOV	DPTR,#MSG_MODE4
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
	CALL	DISP_DIRECT
MODE4_LOOP:
	MOV	A,DISP_TYPE
	MOV	R1,#BUFFER1
	CALL	NUM_CONVERT
	MOV	DPTR,#MLED7
	MOV	A,BUFFER1+2
	MOVX	@DPTR,A
	CALL	EN_KEY_INT
	MOV	DPTR,#T_KEY_MODE4
	MOV	R0,#DISP_TYPE	;будем менять @R0
	MOV	R7,#06H		;устанавливаем пределы изменения @R0
	MOV	R6,#0H
	CALL	CASE_OF_KEY
	JMP	MODE4_LOOP
;***************************************
;5th click
BUFFER_R0_VIEW:
;просмотр буфера R0
;выводится относительное значение POINTER0,
;затем содержимое буфера:
;ex.: 01FE: C7
	CALL	DELAY_200
	CALL	DI_UART
	MOV	DPTR,#MLED4
	MOV	A,#":"
	MOVX	@DPTR,A

	MOV	VPOINTER0,POINTER0
	MOV	VPOINTER0+1,POINTER0+1

;вычисляем относительное значение VPOINTER0,
;результат в симв. HEX виде
;помещается в BUFFER1
BUFFER_R0_VIEW2:
	MOV	DPH,POINTER0
	MOV	DPL,POINTER0+1
	MOV	DPH1,VPOINTER0
	MOV	DPL1,VPOINTER0+1
	CALL	SUB_DPTR
	JNC	BUFFER_R0_VIEW4	;DPTR уже содержит смещение P-VP
	MOV	A,DPL
	CPL	A
	MOV	DPL1,A
	MOV	A,DPH
	CPL	A
	MOV	DPH1,A
	INC	DPS
	INC	DPTR
	INC	DPS
	MOV	DPTR,#SIZE_OF_BUFFER0
	CALL	SUB_DPTR
BUFFER_R0_VIEW4:
	CALL	BIN2ASCII_HEX
;выводим значение VPOINTER0 на дисплей
	MOV	DPTR,#MLED0
	MOV	R0,#BUFFER1
	MOV	R1,#4
BUFFER_R0_VIEW0:
	MOV	A,@R0
	MOVX	@DPTR,A
	INC	DPTR
	INC	R0
	DJNZ	R1,BUFFER_R0_VIEW0
;вывод в правые два разряда 
	MOV	DPH,VPOINTER0
	MOV	DPL,VPOINTER0+1
	MOVX	A,@DPTR
	MOV	DPTR,#MLED6
	CALL	DISP_SYM

	CALL	EN_KEY_INT
	
	MOV	R0,#0		;номер буфера
	MOV	DPTR,#T_BUFFER_R0_VIEW
	CALL	CASE_OF_KEY
	JMP	BUFFER_R0_VIEW2
;***************************************
;6th click
BUFFER_R1_VIEW:
;просмотр буфера R1
;выводится относительное значение VPOINTER0,
;затем содержимое буфера:
;ex.: 01FE: C7
	CALL	DELAY_200
	CALL	DI_UART
	MOV	DPTR,#MLED4
	MOV	A,#":"
	MOVX	@DPTR,A

	MOV	VPOINTER1,POINTER1
	MOV	VPOINTER1+1,POINTER1+1

;вычисляем относительное значение VPOINTER0,
;результат в симв. HEX виде
;помещается в BUFFER1
BUFFER_R1_VIEW2:
	MOV	DPH,POINTER1
	MOV	DPL,POINTER1+1
	MOV	DPH1,VPOINTER1
	MOV	DPL1,VPOINTER1+1
	CALL	SUB_DPTR
	JNC	BUFFER_R1_VIEW4	;DPTR уже содержит смещение P-VP
	MOV	A,DPL
	CPL	A
	MOV	DPL1,A
	MOV	A,DPH
	CPL	A
	MOV	DPH1,A
	INC	DPS
	INC	DPTR
	INC	DPS
	MOV	DPTR,#SIZE_OF_BUFFER1
	CALL	SUB_DPTR
BUFFER_R1_VIEW4:
	CALL	BIN2ASCII_HEX
;выводим значение VPOINTER1 на дисплей
	MOV	DPTR,#MLED0
	MOV	R0,#BUFFER1
	MOV	R1,#4
BUFFER_R1_VIEW0:
	MOV	A,@R0
	MOVX	@DPTR,A
	INC	DPTR
	INC	R0
	DJNZ	R1,BUFFER_R1_VIEW0
;вывод в правые два разряда 
	MOV	DPH,VPOINTER1
	MOV	DPL,VPOINTER1+1
	MOVX	A,@DPTR
	MOV	DPTR,#MLED6
	CALL	DISP_SYM

	CALL	EN_KEY_INT
	
	MOV	R0,#1		;номер буфера
	MOV	DPTR,#T_BUFFER_R1_VIEW
	CALL	CASE_OF_KEY
	JMP	BUFFER_R1_VIEW2
;***************************************
;***************************************
;** сюда попадаем по 7-му нажатию "*"
;** клавиши "<" и ">" меняют (TEMP1)
KEY_MODE7:
	CALL	DI_UART		;запрет прерываний UARTs
	CALL	DELAY_200
;	MOV	A,#80H
;	CALL	FLASH
	MOV	DPTR,#MSG_MODE7
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
	CALL	DISP_DIRECT
MODE7_LOOP:
	MOV	A,TEMP1
	MOV	R1,#BUFFER1
	CALL	NUM_CONVERT
	MOV	DPTR,#MLED7
	MOV	A,BUFFER1+2
	MOVX	@DPTR,A
	CALL	EN_KEY_INT
	MOV	DPTR,#T_KEY_MODE7
	MOV	R0,#TEMP1	;будем менять @R0
	MOV	R7,#06H		;устанавливаем пределы изменения @R0
	MOV	R6,#01H
	CALL	CASE_OF_KEY
	JMP	MODE7_LOOP
;***************************************
;** сюда попадаем по 8-му нажатию "*"
;** клавиши "<" и ">" меняют (NRZ_INV)
KEY_MODE8:
	CALL	DI_UART		;запрет прерываний UARTs
	CALL	DELAY_200
;	MOV	A,#80H
;	CALL	FLASH
	MOV	DPTR,#MSG_MODE8
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
	CALL	DISP_DIRECT
MODE8_LOOP:
	JB	NRZ_INV,MODE8_LOOP1
	MOV	A,#'0'
	JMP	MODE8_LOOP2
MODE8_LOOP1:
	MOV	A,#'1'
MODE8_LOOP2:
	MOV	DPTR,#MLED7
	MOVX	@DPTR,A
	CALL	EN_KEY_INT
	MOV	DPTR,#T_KEY_MODE8
	CALL	CASE_OF_KEY
	JMP	MODE8_LOOP
;***************************************
CHANGE_NRZ_INV_BIT:
;** процедура изменяет 
;бит NRZ_INV
; возврат - jmp по адресу
;** [(R5)(R4)].
	CPL	NRZ_INV
	MOV	A,R4
	PUSH	A
	MOV	A,R5
	PUSH	A
	RET
;***************************************
