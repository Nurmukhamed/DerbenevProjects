;***************************************
DISP_DIRECT:
;** вывод на дисплей с позиции DPTR1
;** из ВПП с позиции DPTR
;** вплоть до первого встреченного
;** байта 0FFH исключительно ***********
DISP_DIRECT2:
	CLR	A
	MOVC	A,@A+DPTR
	CJNE	A,#0FFH,DISP_DIRECT1
	RET
DISP_DIRECT1:
	INC	DPS
	MOVX	@DPTR,A
	INC	DPTR
	INC	DPS
	INC	DPTR
	JMP	DISP_DIRECT2
;***************************************
DISP_RDM:
;** вывод на дисплей с позиции DPTR
;** содержимого буфера (#R1) вплоть до 
;** первого всьреченного #0FFh
DISP_RDM2:
	CJNE	@R1,#0FFH,DISP_RDM1
	RET
DISP_RDM1:
	MOV	A,@R1
	MOVX	@DPTR,A
	INC	R1
	INC	DPTR
	JMP	DISP_RDM2
;***************************************
BLINK_ON:
	PUSH	A
	PUSH	DPH
	PUSH	DPL
	MOV	DPTR,#CWRD
	MOVX	A,@DPTR
	ORL	A,#10H		;устанавливаем бит BL в регистре контроля
	MOVX	@DPTR,A		;дисплея
	POP	DPL
	POP	DPH
	POP	A
	RET
;***************************************
BLINK_OFF:
	PUSH	A
	PUSH	DPH
	PUSH	DPL
	MOV	DPTR,#CWRD
	MOVX	A,@DPTR
	ANL	A,#EFH		;сбрасываем бит BL в регистре контроля
	MOVX	@DPTR,A		;дисплея
	POP	DPL
	POP	DPH
	POP	A
	RET
;***************************************
DISP_RST:
	MOV	DPTR,#CWRD
	MOVX	A,@DPTR
	ORL	A,#80H		;устанавливаем бит 7 в регистре контроля
	MOVX	@DPTR,A		;дисплея - сброс!
	MOV	A,#200		;обязательная задержка для корректного 
	CALL	DELAY_A		;сброса дисплея
	RET
;***************************************
DISP_BRIGHT:
	PUSH	A
	PUSH	B
	PUSH	DPH
	PUSH	DPL
	MOV	DPTR,#CWRD
	MOVX	A,@DPTR
	MOV	B,BRIGHT
	ANL	B,#07H
	ANL	A,#0F8H		; в регистре контроля
	ORL	A,B
	MOVX	@DPTR,A		;дисплея
	POP	DPL
	POP	DPH
	POP	B
	POP	A
	RET
;***************************************
DISP_SYM:
;** отображаем содержимое А с позиции
;** DPTR+1 (DPTR) в символьном, (HEX. )
;** или десятичном(с позиции DPTR-1) 
;** виде в зависимости 
;** от DISP_TYPE (0, 1, 2 )
	PUSH	A
	PUSH	A
	MOV	R1,#BUFFER1
	MOV	A,DISP_TYPE
	ANL	A,#03H		;деактивируем бит 2, используемый для ответа PC
	JNZ	DISP_SYM1
	POP	A		;вывод А как символ
	INC	DPTR
	MOVX	@DPTR,A
	MOV	@R1,A		;сохраняем А в буфере1 со 1-й позиции
	JMP	DISP_SYM2
DISP_SYM1:
	DJNZ	A,DISP_SYM3
	POP	A
	PUSH	A
	ANL	A,#0F0H		;выделяем старшую тетраду и определяем
	SWAP	A		;ее значение
	CALL	NUM_HEX4
	INC	R1
	MOV	@R1,A		;сохраняем А в буфере1 со 2-й позиции
	POP	A
	ANL	A,#0FH		;выделяем младшую тетраду
	CALL	NUM_HEX4
	INC	R1
	MOV	@R1,A
	JMP	DISP_SYM4
DISP_SYM3:
	POP	A		
	CALL	NUM_CONVERT     ;А помещаем в буфер в символьно-десятичном виде
	DEC_DPTR
	MOV	A,BUFFER1
	MOVX	@DPTR,A
	INC	DPTR
DISP_SYM4:
	MOV	A,BUFFER1+1
	MOVX	@DPTR,A
	INC	DPTR
	MOV	A,BUFFER1+2
	MOVX	@DPTR,A
DISP_SYM2:
	POP	A
	RET
;***************************************
FLASH:
	CLR	A
	INC	A
	MOVX	@DPTR,A
	MOV	DPTR,#CWRD
	MOVX	A,@DPTR
	ORL	A,#08H
	RET
;***************************************
DISP_SCROLL:
;сдвиг содержимого дисплея на 1 поз. влево
	PUSH	A
	MOV	R1,#7
	MOV	DPTR,#MLED0
	INC	DPS
	MOV	DPTR,#MLED0
	INC	DPS
DISP_SCROLL1:
	INC	DPTR
	MOVX	A,@DPTR
	INC	DPS
	MOVX	@DPTR,A
	INC	DPTR
	INC	DPS
	DJNZ	R1,DISP_SCROLL1
	MOV	A,#" "
	MOVX	@DPTR,A
	POP	A
	RET
