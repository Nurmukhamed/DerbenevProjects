;декодер NRZ
;COUNT_TICKS  - счетчик "тиков"
;NRZ_FLAGS    - побитно доступный регистр флагов декодера
;INCOMING_BIT - входящий бит
;F_IB	      - пришел бит
;NRZ_TICK     - значение бита в прошлом цикле
;NRZ_INV      - 0-не инвертируем входящий бит, 1-инвертируем

DCD_NRZ:
	JB	NRZ_TICK,DCD_NRZ2
;в прошлый раз был 0
	JNB	NRZ_INPUT,DCD_NRZ3	;все еще 0, перехода не было
;был переход 0->1
	JMP	DCD_NRZ4
DCD_NRZ2:
;был 1
	JB	NRZ_INPUT,DCD_NRZ3	;все еще 1, перехода не было
;был переход 1->0
DCD_NRZ4:
;синхронизация
	MOV	COUNT_TICKS,#3		;TEMP1
DCD_NRZ3:
	MOV	C,NRZ_INPUT
	MOV	NRZ_TICK,C
	DJNZ	COUNT_TICKS,DCD_NRZ1   	;если этот счетчик обнуляется,читаем бит
;читаем значение бита 
	MOV	COUNT_TICKS,#6		;восстанавливаем счетчик
	MOV	C,NRZ_INPUT
	JB	NRZ_INV,DCD_NRZ5	;не инвертируем вх. последовательность
	CPL	C			;dev.
DCD_NRZ5:
	MOV	INCOMING_BIT,C
	SETB	F_IB
DCD_NRZ1:
;	RET
