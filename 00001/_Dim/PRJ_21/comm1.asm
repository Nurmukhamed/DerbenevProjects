;used - SET_COM0, WAIT_I_TI
;***************************************
SEND_XDATA_PC:
;** вывод на TxD0 строки символов из ВПД,
;** начиная с адреса DPTR, конец 
;** строки - DPTR1
;** передача каждого символа сопровождается
;** ожиданием прерывания передатчика (!)
	MOV	C,ES0
	MOV	TEMP_BIT,C
	CALL	SET_COM0
	SETB	ES0
SEND_XDATA_PC2:
	PUSH	DPH
	PUSH	DPL
	CALL	SUB_DPTR
	MOV	A,DPH
	ORL	A,DPL
	POP	DPL
	POP	DPH
	JZ	SEND_XDATA_PC1
	MOVX	A,@DPTR
	SETB	FLAGS.2
	MOV	SBUF,A
	CALL	WAIT_I_TI
	INC	DPTR
	JMP	SEND_XDATA_PC2
SEND_XDATA_PC1:
	MOV	C,TEMP_BIT
	MOV	ES0,C
	RET
