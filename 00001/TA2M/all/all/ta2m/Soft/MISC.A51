$INCLUDE (reg52.inc)	;
;$INCLUDE (..\..\inc\reg52.inc)	;

; Подключение AD7894:
CLK	equ	P1.1
DR		equ 	P1.2
CONV	equ	P1.6
; Подключение DAC1220:
CK		equ	P1.3
DT		equ	P1.4

;	Инструкции ЦАПа:
WriteCmR	equ	00100100b	; Запись 2-х байт в регистр комманд
ReadCmR0	equ	10000101b	; Чтение младшего байта регистра комманд
WriteDIR	equ	00100000b	; Запись 2-х байт в регистр данных
;	Команды ЦАПа:
CalibrRstCmd	equ	2A40h	; 0010 1010	0100 0000
CalibrDACCmd	equ	2841h	; 0010 1000	0100 0001
;WaitCalibrCmd	equ	
;
SetDelay	Macro	H, L
	mov	r7, #L
	mov	r6, #H
	call	_Delay
	EndM
;
;
PUBLIC _Lo				; мл. байт от int
PUBLIC _Hi				; ст. байт от int
PUBLIC _RotL 		; rotate 1-ый char на 2-ой char бит влево
PUBLIC _ReadEEPROM	; чтение EEPROM по абсолютному адресу
PUBLIC _WriteEEPROM		; запись в EEPROM по абсолютному адресу
PUBLIC readADC						; чтение int из АЦП
PUBLIC	 ADC_V							;то же без запуска
PUBLIC _writeDAC					; запись int в ЦАП
PUBLIC _chars_to_int			;int=char1+256*char2
PUBLIC InitDAC			; Инициализация ЦАП при включении питания
PUBLIC _Delay

MISC 	SEGMENT CODE

RSEG MISC

_Lo:                 
            ret
;
_Hi:     
            mov A,R6
            mov R7,A
            ret
;            
_Pos:
	    inc R7
	    clr A
	    setb C
l000:    rlc A
	    djnz R7,l000
	    mov R7,A
	    ret        
;
_RotL:
	mov	A,R5
	jz	exRotL
	mov	A,R7
rotL:
	rl	A
	djnz	R5,rotL
	mov	R7,A	
exRotL:
	ret	
;
_ReadEEPROM:
	    orl 96H,#08h
	    mov DPL,R7
	    mov DPH,R6
;	    movx A,@DPTR
;	    mov R6,A
;	    inc DPTR
	    movx A,@DPTR
	    mov R7,A
	    anl 96H,#0F7h
	    ret
;            
_WriteEEPROM:
	    mov DPL,R7
	    mov DPH,R6
;	    mov A,R4
;	    orl 96H,#18h
;	    movx @DPTR,A
;l001:    mov A,96H
;	    anl A,#2
;	    jz l001
;	    anl 96H,#0EFh
;	    inc DPTR
	    mov A,R5
	    orl 96H,#18h
	    movx @DPTR,A
l002:    mov A,96H
	    anl A,#2
	    jz l002
	    anl 96H,#0E7h
	    ret
;            
_chars_to_int:					;int=char1+256*char2
		  mov	A,R5
		  mov	R6,A
		  ret	
;
;		Подпрограммы, модернизированные и дополненные Ильиным С.Н.
;		---------------------------------------------------------
;
InitDAC:	; Инициализация ЦАПа (диапазон частот кварца = 2,136...2,5 МГц определяется здесь!)
	clr	CK				; Будем работать при нулевом уровне на CK
	mov	r6, #255		; Подождём > 25 мс
	call	_Delay
	setb	CK				; Начинаем формировать сбрасывающую последовательность
	SetDelay	1, 155	; Формируем t1 < 320 мкс
	clr	CK
	nop					; Формируем t2 > 4.7 мкс
	nop
	nop
	nop
	setb	CK
	SetDelay	2, 98		; Формируем t3 < 720 мкс
	clr	CK
	nop					; Формируем t2 > 4.7 мкс
	nop
	nop
	nop
	setb	CK
	SetDelay	2, 218	; Формируем t4 < 960 мкс
	clr	CK
	mov	r6, #255
	call	_Delay
;
	call	SelfCalibrDAC	; Выполняем самокалибровку ЦАПа
	ret
;
readADC:
;	mov	r6, #0
;	mov	r7, #0
;	ret
	
	clr	CONV	; Запустить преобразование
	setb	CONV
	nop			; Надо немного подождать...
ADC_V:	; Вход без запуска преобразования
;	mov	r6, #0
;	mov	r7, #0
;	ret

	call	InFromADC
	jnb	Acc.5, RADC6
	orl	a, #11000000b	; Раз число отрицательное, то и старшие биты = 1
RADC6:
	mov	r6, a
	call	InFromADC
	mov	r7, a
	ret
;
_writeDAC:
;	ret
	
	mov	r3, #2
_wDAC:
	clr	c
	mov	a, r7
	rlc	a
	mov	r7, a
	mov	a, r6
	rlc	a
	mov	r6, a
	djnz	r3, _wDAC
	mov	a, #WriteDIR
	call	OutToDAC
	mov	a, r6
	call	OutToDAC
	mov	a, r7
	call	OutToDAC
	ret
;
_Delay:
	djnz	r7, _Delay
	djnz	r6, _Delay
	ret
;
SelfCalibrDAC:
	mov	a, #WriteCmR	; Сбрасываем ЦАП
	call	OutToDAC
	mov	a, #high(CalibrRstCmd)
	call	OutToDAC
	mov	a, #low(CalibrRstCmd)
	call	OutToDAC
	SetDelay	1, 1
;
	mov	a, #WriteCmR	; Задаём режим калибровки
	call	OutToDAC
	mov	a, #high(CalibrDACCmd)
	call	OutToDAC
	mov	a, #low(CalibrDACCmd)
	call	OutToDAC
	mov	r4, #25
	mov	r5, #0
SCDAC:
	SetDelay	1, 2			; Дотягиваем до t14 >= 19.2 мкс
	mov	a, #ReadCmR0
	call	OutToDAC
	call	InFromDAC
	jnb	Acc.0, SCDAC10	; Калибровка закончилась?
	djnz	r5, SCDAC
	djnz	r4, SCDAC
SCDAC10:
	ret						; Закончилась!
;
OutToDAC:
	mov	r3, #8	; r3 - переменная цикла
OTDAC:
	setb	CK
	rlc	a
	mov	DT, c
	clr	CK
	djnz	r3, OTDAC
	setb	DT	; А может сейчас надо будет принимать что-то...
	ret
;
InFromDAC:
	mov	r3, #8	; r3 - переменная цикла
IFDAC:
	setb	CK
	mov	c, DT
	rlc	a
	clr	CK
	djnz	r3, IFDAC
	ret
;
InFromADC:
	mov	r3, #8	; r3 - переменная цикла
IFADC:
	setb	CLK
	mov	c, DR
	rlc	a
	clr	CLK
	djnz	r3, IFADC
	ret
;
	End







































































