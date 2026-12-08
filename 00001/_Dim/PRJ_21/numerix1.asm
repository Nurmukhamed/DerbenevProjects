;***************************************
;** помещаем в А шеснадцатеричный символ 
;** его исходного(A<16) значения
NUM_HEX4:	
	MOV	B,#10
	CALL	COMPARE_B
	JC	NUM_HEX41	;А меньше 10
	CLR	C		;А больше равно 10
	SUBB	A,#10
	ADD	A,#41H		;смещение для знакогенератора "ABCDEF"
	JMP	NUM_HEX42
NUM_HEX41:
	ADD	A,#30H		;смещение для знакогенератора "0123456789"
NUM_HEX42:
	RET
;***************************************
NUM_CONVERT:
;** преобразуем число, находящееся в А
;** к символьному виду [(сот.)(дес.)(ед.)],
;** размещая в РПД с позиции @R1

	MOV	B,#100		;вычисляем кол-во сотен в A
	DIV	AB		;A содержит число сотен
	CALL	NUM_SYMB	;запись с коррекцией по кодовой странице
	XCH	A,B		;загружаем в A остаток от деления
	MOV	B,#10		;вычисляем кол-во десятков
	DIV	AB		;A содержит число десятков
	CALL	NUM_SYMB	;запись с коррекцией по кодовой странице
	XCH	A,B		;остаток в B - это число единиц
	CALL	NUM_SYMB
	RET

NUM_SYMB:
;** смещение по к.с. и запись
	PUSH	A
	ADD	A,#30H
	MOV	@R1,A
	INC	R1
	POP	A
	RET

;***************************************
;** эквивалент отсутствующей команды  CMP  A,B
COMPARE_B:
	CLR	C
	PUSH	A
	SUBB	A,B
	POP	A
	RET
;***************************************
INC_POINTER:
;R0 содержит #адрес, MSB
;R7 содержит #адрес верхушки, MSB
	MOV	R1,R7
	PUSH	R0
;	INC	R0				;указываем на MSB
;	INC	R1
	MOV	A,@R0
	MOV	B,@R1
	CJNE	A,B,INC_POINTER2
	INC	R0
	INC	R1
	MOV	A,@R0
	MOV	B,@R1
	CJNE	A,B,INC_POINTER2
	POP	R0
	JMP	INC_POINTER1
INC_POINTER2:
	POP	R0
	INC	R0
	MOV	A,@R0
	INC	@R0
	INC	A
	JNZ	INC_POINTER1
	DEC	R0
	INC	@R0
INC_POINTER1:
	PUSH	R4
	PUSH	R5
	RET
;***************************************
DEC_POINTER:
;R0 содержит #адрес, MSB
;R6 содержит #адрес дна     , MSB
	MOV	R1,R6
	PUSH	R0
;	INC	R0				;указываем на MSB
;	INC	R1
	MOV	A,@R0
	MOV	B,@R1
	CJNE	A,B,DEC_POINTER2
	INC	R0
	INC	R1
	MOV	A,@R0
	MOV	B,@R1
	INC	R0
	CJNE	A,B,DEC_POINTER2
	POP	R0
	JMP	DEC_POINTER1
DEC_POINTER2:
	POP	R0
	INC	R0
	MOV	A,@R0
	DEC	@R0
	JNZ	INC_POINTER1
	DEC	R0
	DEC	@R0
DEC_POINTER1:
	PUSH	R4
	PUSH	R5
	RET
;***************************************
CALC_REL_POINTER:
;вычисление разности DPTR=DPTR-DPTR1 
;и запись результата в BUFFER1 в символьном 
;виде(4 байта)
	CALL	SUB_DPTR		;DPTR=DPTR-DPTR1
BIN2ASCII_HEX:
	MOV	R0,#BUFFER1
	MOV	A,DPH
	SWAP	A
	CALL	NUM_HEX_SHIFT_R0
	INC	R0
	MOV	A,DPH
	CALL	NUM_HEX_SHIFT_R0
	INC	R0
	MOV	A,DPL
	SWAP	A
	CALL	NUM_HEX_SHIFT_R0
	INC	R0
	MOV	A,DPL
	CALL	NUM_HEX_SHIFT_R0
	RET

NUM_HEX_SHIFT_R0:
	ANL	A,#0FH
	CALL	NUM_HEX4
	MOV	@R0,A
	RET
;***************************************
SUB_DPTR:
;вычитание DPTR=DPTR-DPTR1
	CLR	C
	MOV	A,DPL
	SUBB	A,DPL1
	MOV	DPL,A
	MOV	A,DPH
	SUBB	A,DPH1
	MOV	DPH,A
	RET
;***************************************
INC_VPOINTER:
	MOV	A,R0
	MOV	B,A
	RL	A
	RL	A
	ADD	A,B		;multiply A*6
	ADD	A,B
	MOV	R2,A            ;save base bias
	MOV	DPTR,#T_BUFFERS
	MOVC	A,@A+DPTR	;MSB of pointer
	MOV	R1,A

	MOV	DPH,@R1
	INC	R1
	MOV	DPL,@R1
	INC	DPTR
	MOV	@R1,DPL
	DEC	R1
	MOV	@R1,DPH

	MOV	DPTR,#T_BUFFERS

	MOV	A,R2
	ADD	A,#4		;смещение на TOP
	MOVC	A,@A+DPTR	;MSB of TOP address
	CLR	C
	SUBB	A,@R1		;@R1 - VPOINTER, MSB
	JZ	INC_VPOINTER3	;если старшие байты равны...
	JNC	INC_VPOINTER1	;@R1 < VPOINTER(MSB)
	INC	R1
	JMP	INC_VPOINTER2
INC_VPOINTER3:
	MOV	A,R2
	ADD	A,#5
	INC	R1
	MOVC	A,@A+DPTR	;LSB of TOP address
	CLR	C
	SUBB	A,@R1		;@R1 - VPOINTER, LSB
	JNC	INC_VPOINTER1
INC_VPOINTER2:
;VPOINTER more than TOP
	MOV	A,R2
	ADD	A,#3		;STACK - LSB
	MOVC	A,@A+DPTR
	MOV	@R1,A
	MOV	A,R2
	ADD	A,#2		;STACK - MSB
	DEC	R1
	MOVC	A,@A+DPTR
	MOV	@R1,A
INC_VPOINTER1:
	PUSH	R4
	PUSH	R5
	RET
;***************************************
DEC_VPOINTER:
	MOV	A,R0
	MOV	B,A
	RL	A
	RL	A
	ADD	A,B		;multiply A*6
	ADD	A,B
	MOV	R2,A            ;save base bias
	MOV	DPTR,#T_BUFFERS
	MOVC	A,@A+DPTR	;MSB of pointer
	MOV	R1,A

	MOV	DPH,@R1
	INC	R1
	MOV	DPL,@R1
	DEC_DPTR
	MOV	@R1,DPL
	DEC	R1
	MOV	@R1,DPH

	MOV	DPTR,#T_BUFFERS

	MOV	A,R2
	ADD	A,#2		;смещение на TOP
	MOVC	A,@A+DPTR	;MSB of STACK address
	CLR	C
	SUBB	A,@R1		;@R1 - VPOINTER, MSB
	JZ	DEC_VPOINTER3
	JC	DEC_VPOINTER1
	INC	R1
	JMP	DEC_VPOINTER2
DEC_VPOINTER3:
	MOV	A,R2
	ADD	A,#3
	INC	R1
	MOVC	A,@A+DPTR	;LSB of STACK address
	CLR	C
	SUBB	A,@R1		;@R1 - VPOINTER, LSB
	JC	DEC_VPOINTER1
DEC_VPOINTER2:
;VPOINTER less than STACK
	MOV	A,R2
	ADD	A,#5		;TOP - LSB
	MOVC	A,@A+DPTR
	MOV	@R1,A
	MOV	A,R2
	ADD	A,#4		;TOP - MSB
	DEC	R1
	MOVC	A,@A+DPTR
	MOV	@R1,A
DEC_VPOINTER1:
	PUSH	R4
	PUSH	R5
	RET
