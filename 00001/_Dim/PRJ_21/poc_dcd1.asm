;***детект преамбулы, настройка на скорость, считывание в буфер слов данных***
;
;флаги:
;F_PREAMBULE	;детектирована преамбула
;F_BATCH	;детектировано синхрослово, читаем данные
;F_CW		;считано слово данных, размещено в буфере
;
;переменные:
;DLL		;младший байт линии задержки, сдвигается влево!
;COUNT_PATTERN	;счетчик числа несовпадений при сравнении слов и ЛЗ
;COUNT_BITS	;счетчик битов в цикле чтения данных
;COUNT_CW	;счетчик слов в цикле чтения данных
;TIME3		;внешняя переменная, декрементируется в цикле прерывания C/T0
;CNT0		;делитель в цикле прерывания C/T0
;
;константы	;
;ERROR_LEVEL	;порог принятия решения для определения преамбулы
;ERROR_LEVEL2	;порог принятия решения для определения синхрослова
;DL_LENGTH	;длина ЛЗ в байтах

POC_DCD:
	JBC	F_IB,POC_DCD0
	JMP	POC_DCD1
POC_DCD0:
;-----------------------------------------------
;|   DLL    |  DLL+1    |  DLL+2   |  DLL+3    | <<-- Incoming Bit
;-----------------------------------------------
	MOV	C,INCOMING_BIT
	MOV	R0,#DLL+3	;DLL - least byte of delay line
	MOV	R1,#DL_LENGTH
POC_DCD2:
	MOV	A,@R0
	RLC	A
	MOV	@R0,A
	DEC	R0
	DJNZ	R1,POC_DCD2


;для отладки:
	JB	INCOMING_BIT,POC_DCD_A1
	MOV	A,#'0'
	JMP	POC_DCD_A2
POC_DCD_A1:
	MOV	A,#'1'
POC_DCD_A2:
	MOV	DPTR,#MLED5
	MOVX	@DPTR,A

;	SETB	FLAGS.2
;	MOV	SBUF,DLL+3
;	CALL	WAIT_I_TI
;	SETB	FLAGS.2
;	MOV	SBUF,DLL+2
;	CALL	WAIT_I_TI
;	SETB	FLAGS.2
;	MOV	SBUF,DLL+1
;	CALL	WAIT_I_TI
;	SETB	FLAGS.2
;	MOV	SBUF,DLL
;	CALL	WAIT_I_TI
;	SETB	FLAGS.2
;	MOV	SBUF,#13
;	CALL	WAIT_I_TI
;	SETB	FLAGS.2
;	MOV	SBUF,#'1'
;	CALL	WAIT_I_TI
;	RET
	

	JNB	F_PREAMBULE,POC_DCD20	
	JMP	POC_DCD7                ;обнаружена преамбула, поиск синхрослова
POC_DCD20:	
	JNB	F_BATCH,POC_DCD29	
        JMP	POC_DCD3                ;уже читаем данные
;-------------------------------------------------
POC_DCD29:
;check with pattern for 2400
	MOV	R0,#DLL		;least byte of delay line
	MOV	R1,#(DL_LENGTH/2)
	MOV	COUNT_PATTERN,#0
POC_DCD21:
	MOV	A,#0AAH
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	DJNZ	R1,POC_DCD21
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL
	JC	POC_DCD4

	MOV	R0,#DLL		;least byte of delay line
	MOV	R1,#(DL_LENGTH/2)
	MOV	COUNT_PATTERN,#0
POC_DCD22:
	MOV	A,#055H
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	DJNZ	R1,POC_DCD22
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL
	JC	POC_DCD4

;dev.

	JMP	POC_DCD1

;-------------------------------------------------
;check with pattern for 1200
	MOV	R0,#DLL		;least byte of delay line
	MOV	R1,#(DL_LENGTH/2)
	MOV	COUNT_PATTERN,#0
POC_DCD23:
	MOV	A,#033H
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	DJNZ	R1,POC_DCD23
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL
	JC	POC_DCD5

	MOV	R0,#DLL		;least byte of delay line
	MOV	R1,#(DL_LENGTH/2)
	MOV	COUNT_PATTERN,#0
POC_DCD24:
	MOV	A,#099H
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	DJNZ	R1,POC_DCD24
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL
	JC	POC_DCD5
;dev.

	JMP	POC_DCD1

;-------------------------------------------------
;check with pattern for 512
	MOV	R0,#DLL		;least byte of delay line
	MOV	R1,#DL_LENGTH
	MOV	COUNT_PATTERN,#0
POC_DCD25:
	MOV	A,#00FH
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	DJNZ	R1,POC_DCD25
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL
	JC	POC_DCD6

	MOV	R0,#DLL		;least byte of delay line
	MOV	R1,#DL_LENGTH
	MOV	COUNT_PATTERN,#0
POC_DCD26:
	MOV	A,#087H
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	DJNZ	R1,POC_DCD26
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL
	JC	POC_DCD6
	JMP	POC_DCD1
;-------------------------------------------------
POC_DCD4:
;обнаружена преамбула 2400
	JMP	POC_DCD61
;-------------------------------------------------
POC_DCD5:
;обнаружена преамбула 1200
;	MOV	REFRESH_L,#CT0_ITEM_1200_L	;
;	MOV	REFRESH_H,#CT0_ITEM_1200_H	;
	JMP	POC_DCD61
;-------------------------------------------------
POC_DCD6:
;обнаружена преамбула 512
;	MOV	REFRESH_L,#CT0_ITEM_0512_L	;
;	MOV	REFRESH_H,#CT0_ITEM_0512_H	;
;-------------------------------------------------
POC_DCD61:
	SETB	F_PREAMBULE
	MOV	CNT0_MAX,#14				;Time Out for SC search
	MOV	TIME3,#255
	JMP	POC_DCD1
;-------------------------------------------------
POC_DCD7:
	MOV	A,TIME3
	JNZ	POC_DCD73
;time out
	CLR	F_PREAMBULE
	MOV	CNT0_MAX,#2				

;dev.
;	MOV	REFRESH_L,#CT0_ITEM_2400_L	;
;	MOV	REFRESH_H,#CT0_ITEM_2400_H	;
	JMP	POC_DCD1

POC_DCD73:
	MOV	COUNT_PATTERN,#0
	MOV	R0,#SC		;synchronizayion codeword
	MOV	R1,#DLL
	MOV	R2,#DL_LENGTH
POC_DCD72:
	MOV	A,@R1
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	INC	R1
	DJNZ	R2,POC_DCD72
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL2
	JNC	POC_DCD1
;SC detected
	CLR	F_PREAMBULE
	SETB	F_BATCH
	MOV	COUNT_CW,#0
	MOV	COUNT_BITS,#32
	JMP	POC_DCD1
;-------------------------------------------------
POC_DCD3:
;читаем CodeWords
	DJNZ	COUNT_BITS,POC_DCD1
	MOV	COUNT_BITS,#32
	INC	COUNT_CW
	MOV	A,COUNT_CW
	CJNE	A,#17,POC_DCD31
;считано 16 codewords, детект синхрослова:
	MOV	COUNT_PATTERN,#0
	MOV	R0,#SC		;synchronizayion codeword
	MOV	R1,#DLL
	MOV	R2,#DL_LENGTH
POC_DCD34:
	MOV	A,@R1
	XRL	A,@R0
	CALL	COUNTER_ONE
	INC	R0
	INC	R1
	DJNZ	R2,POC_DCD34
	CLR	C
	MOV	A,COUNT_PATTERN
	SUBB	A,#ERROR_LEVEL2
	JNC	POC_DCD35
;SC detected
	MOV	COUNT_CW,#0
	MOV	COUNT_BITS,#32
	JMP	POC_DCD1
POC_DCD35:
;синхрослова нет - возврат таймера на максимальную скорость, снятие флага
	CLR	F_BATCH
	MOV	CNT0_MAX,#2				

;dev.
;	MOV	REFRESH_L,#CT0_ITEM_2400_L	;
;	MOV	REFRESH_H,#CT0_ITEM_2400_H	;
	JMP	POC_DCD1

POC_DCD31:
;в линии задержки очередное CodeWord
	MOV	R0,#DLL
	MOV	R1,#BUFFER1
	MOV	R2,#DL_LENGTH
POC_DCD32:
	MOV	A,@R0
	MOV	@R1,A
	DJNZ	R2,POC_DCD32
	SETB	F_CW

POC_DCD1:
	RET
;-------------------------------------------------
T_SC1:
	LONG	SC1	;synchro codeword 1
;-------------------------------------------------

COUNTER_ONE:
;считаем число единиц в аккумуляторе
	MOV	R3,#9
COUNTER_ONE2:
	RLC	A
	DJNZ	R3,COUNTER_ONE3
	RET
COUNTER_ONE3:
	JNC	COUNTER_ONE2
	INC	COUNT_PATTERN
	JMP	COUNTER_ONE2
;-------------------------------------------------
