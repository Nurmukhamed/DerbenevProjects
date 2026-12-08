;========================================================================
;
;
;
;
;
;========================================================================
         list   p=16f877            ; list directive to define processor
	#include <p16f877.inc>        ; processor specific variable definitions
	
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_OFF & _LVP_OFF & _DEBUG_OFF & _CPD_OFF 
;========================================================================
;
;
; BANK 0
;
INDF		equ	00h;
Tmr0		equ	01h;
PCL_REG		equ	02h;
STATUS		equ	03h;
FSR		equ	04h;
portA		equ	05h;
portB		equ	06h;
portC		equ	07h;
portD		equ	08h;
portE		equ	09h;
PCLath		equ	0Ah;
INTCon		equ	0Bh;
Pir1		equ	0Ch;
Pir2		equ	0Dh;
Tmr1L		equ	0Eh;
Tmr1H		equ	0Fh;
T1Con		equ	10h;
Tmr2		equ	11h;
T2Con		equ	12h;
SSPBuf		equ	13h;
SSPCon		equ	14h;
CCPr1L		equ	15h;
CCPr1H		equ	16h;
CCP1Con		equ	17h;
RCSta		equ	18h;
TXReg		equ	19h;
RCReg		equ	1Ah;
CCPr2L		equ	1Bh;
CCPr2H		equ	1Ch;
CCP2Con		equ	1Dh;
ADResH		equ	1Eh;
ADCon0		equ	1Fh;
;
; BANK 1
;
OPT_REG		equ	01h;
PCL_REG		equ	02h;
STATUS		equ	03h;
FSR		equ	04h;
trisA		equ	05h;
trisB		equ	06h;
trisC		equ	07h;
trisD		equ	08h;
trisE		equ	09h;
PCLath		equ	0Ah;
INTCon		equ	0Bh;
Pie1		equ	0Ch;
Pie2		equ	0Dh;
PCon		equ	0Eh;
SSPcon2		equ	11h;
Pr2		equ	12h;
SSPAdd		equ	13h;
SSPStat		equ	14h;
TXSta		equ	18h;
SPBrg		equ	19h;
ADResL		equ	1Eh;
ADCon1		equ	1Fh;
;
; BANK 2
;
Tmr0		equ	01h;
PCL_REG		equ	02h;
STATUS		equ	03h;
FSR		equ	04h;
portB		equ	06h;
PCLath		equ	0Ah;
INTCon		equ	0Bh;
EEData		equ	0Ch;
EEAdr		equ	0Dh;
EEDatH		equ	0Eh;
EEAdrH		equ	0Fh;
;
; BANK 3
;
OPT_REG		equ	01h;
PCL_REG		equ	02h;
STATUS		equ	03h;
FSR		equ	04h;
trisB		equ	06h;
PCLath		equ	0Ah;
INTCon		equ	0Bh;
EECon1		equ	0Ch;
EECon2		equ	0Dh;
;
;
;
;CBLOCK 0x20		
Tuner_ADR	equ	20h;			
DIV_BYTEH	equ	21h;		
DIV_BYTEL	equ	22h;		
CTRL_BYTE	equ	23h;		
BAND_BYTE	equ	24h;
;		
LCD_CS		equ	25h;		
LCD_PAGE	equ	26h;		
LCD_ADR		equ	27h;		
LCD_DATA	equ	28h;
;		
COUNTER1	equ     29h;		
COUNTER2	equ	2Ah;		
COUNTER3	equ	2Bh;		
TEMP		equ	2Ch;		
STEP		equ	2Dh;
;		
RESULT1		equ 	2Eh;
RESULT2		equ	2Fh;
RESULT3		equ	30h;
RESULT4		equ	31h;
RESULT5		equ	32h;
RESULT6		equ	33h;
RESULT7		equ	34h;
RESULT8		equ	35h;
;
F_CursorH	equ	36h;
F_CursorL	equ	37h;
;
StartBandL	equ	38h;
StartBandH	equ	39h;
StopBandL	equ	3Ah;
StopBandH	equ	3Bh;
;
FreqInd1	equ	3Ch;
FreqInd2	equ	3Dh;
FreqInd3	equ	3Eh;
FreqInd4	equ	3Fh;
;
Atten		equ	40h;
;
F_LNB0		equ	41h;
F_LNB1		equ	42h;
F_LNB2		equ	43h;
F_LNB3		equ	44h;
F_LNB4		equ	45h;
F_DataL		equ	46h;
Control		equ	47h;
H_V		equ	48h;
Gain		equ	49h;
Control2	equ	4Ah;
;
Ku_Freq0	equ	4Bh;
Ku_Freq1	equ	4Ch;
Ku_Freq2	equ	4Dh;
Ku_Freq3	equ	4Eh;
Ku_Freq4	equ	4Fh;
;
C_Freq1		equ	50h;
C_Freq2		equ	51h;
C_Freq3		equ	52h;
C_Freq4		equ	53h;
;
D_Gain1		equ	54h;
D_Gain2		equ	55h;
		
	;ENDC
;
;
;
#define RST	portC,0		;
#define	E	portC,1		;
#define	DI	portC,2		;
#define SCL	portC,3		;
#define SDA	portC,4		;
#define	CS1	portC,5		;
#define	CS2	portC,6		;
#define RDWR	portC,7		;
#define	H_VCtrl	Control,0		;
#define F22Ctrl	Control,1		;
;#define	DOWN	portB,0		;
;#define 	UP	portB,1		;
;#define	BAND_1	portB,2		;
;#define	BAND_2	portB,3		;
;#define	DigAtt	portb,4		;
;#define	Data	portB,5		;
;#define	Clk	portB,6		;
#define	S_Meter	portE,0		;
#define	F22k	portE,1		;
#define	HorVer	portE,2

;=========================================================================
		;ORG	0x0AF8
		;DB	' ','F',' ','r',' ','e',' ','q',0x00

	        ORG     0X0000            ; processor reset vector
		clrf    PCLATH            ; ensure page bits are cleared
  		goto    main              ; go to beginning of program

;
;
;
;
;
;

main
;
; конфигурируем порты C, D, E на выход
;
		bsf	STATUS, RP0
		;movlw	b'00011000'
		;movwf	trisC
		clrf	trisC
		clrf	trisD
		clrf	trisE
;
; порт B для клавиатуты. Биты 0..4 на вход, биты 5..7 на выход - b'11111111' - все на вход
;
		movlw	b'11111111'
		movwf	trisB
;
; порт A конфигурируется как аналоговый, т.е. все биты на вход
;
		movlw	b'00111111'
		movwf	trisA
;
; в регистре АЦП ADCon1 (регистре управления) бит 7 (выравнивание результата) = 0 
; т.е. левое выравнивание. Биты 0..3 конфигурируют канал АЦП (выбор канала) и 
; источник опорного напряжения Vref 
;
		movlw	b'10001001'
		movwf	ADCon1
		bcf	STATUS, RP0
;
; в регистре ADCon0 битами "6" и "7" выбирают источник тактового сигнала для АЦП
; ("10" - Fosc/32 для 20МГц "01" - Fosc/8 для 4МГц). Битами 3..5 выбирают аналоговый канал.
; Бит "0" - включение модуля АЦП (если = 1). Бит "2" (если = 1) - начало преобразования (если бит "0" = 1).
; Эти биты "0" и "2" должны устанавливаться разными командами! Бит "2" сбрасывается аппаратно по
; окончании преобразования. 
;

		movlw	b'01000000'
		movwf	ADCon0
;
; здесь предварительно конфигурируется LCD 
;
;
 		bcf	RDWR		; перевод индикатора в режим записи
;
		bcf	HorVer		; сброс 
		bcf	F22Ctrl		; контрольных
		bcf	F22k		; битов
;
; сброс (Reset) LCD
;
		bcf	RST		; ресет индикатора
		call	Pause		;
		bsf	RST		;
		call	Pause		;
;
		bcf	DI		; бит управления data/instruction для LCD 0-inst, 1-data
;
;
;
		bsf	CS1		; переключение на первый чип
		bcf	CS2		; 
;
		call	LCD_ON		; включить дисплей
;
		;movlw	b'10111000'
		;movwf	LCD_PAGE
		;call	LCDPage
		;movlw	b'01000000'		
		;movwf	LCD_ADR
		;call	Adress
		;movlw	0x0D		; " "
		;call	SendChar
;
; предварительная загрузка регистров вывода информации (стартовое значение)
;
		movlw	0x01		; "1"	
		movwf	FreqInd1
		movlw	0x00		; "0"
		movwf	FreqInd2
		movlw	0x07		; "7"
		movwf	FreqInd3
		movlw	0x08		; "8"
		movwf	FreqInd4
		;movlw	0x0D		; " "
		;call	SendChar
		movlw	0x0A		; "H"
		movwf	H_V
;
		;movlw	0x05		; 5
		;movwf	F_LNB1
		;movlw	0x01		; 1
		;movwf	F_LNB2
		;movlw	0x05		; 5
		;movwf	F_LNB3
		;movlw	0x00		; 0
		;movwf	F_LNB4
		;movlw	0x0D		; " "
		;call	SendChar
		;movlw	0x0D		; " "
		;call	SendChar
;
		movlw	.1
		movwf	Atten	
;
; предварительная конфигурация тюнера
;
homeband
		movlw	b'00101100'	; два байта коэфф. деления начала диапазона  
		movwf	StartBandH	; (950000 + 470000)/125
		movlw	b'01110000'	;	
		movwf	StartBandL	;
;
;
;
ChangeBand
		movlw	b'11000010'	; адрес тюнера
		movwf	Tuner_ADR
;
		movf	StartBandH, w	; старший байт делителя для частоты 950МГц + 480МГц = 1430МГц
		movwf	DIV_BYTEH
;
		movf	StartBandL, w	; младший байт делителя для частоты 950МГц + 480МГц = 1430МГц
		movwf	DIV_BYTEL
;
		movlw	b'11001110'	; контрольный байт
		movwf	CTRL_BYTE
;
		movlw	b'00000000'	; байт диапазона
		movwf	BAND_BYTE
;
		movlw	b'00010000'	; шаг перестройки тюнера ( 2МГц > 2000/125=16 )
		movwf	STEP		
;
;
;******************************************************************************
; основная управляющая программа
;******************************************************************************
;
Start
		incf	Control2, f
		btfss	Control2, 1
		goto	$+3
		call	IndGain
		bcf	Control2, 0
		bcf	Control2, 1
;
		bsf	CS1
		bcf	CS2
;
		movf	StartBandH, w	; старший байт делителя для частоты 950МГц + 480МГц = 1430МГц
		movwf	DIV_BYTEH
		movf	StartBandL, w	; младший байт делителя для частоты 950МГц + 480МГц = 1430МГц
		movwf	DIV_BYTEL
;
		movf	StartBandL, w	; вычисляем положение курсора
		movwf	F_CursorL	; относительно начальной 
		movlw	b'00000100'	; частоты диапазона (гетеродина!)
		addwf	StartBandH, w	; на 1-м 950.000(Fнач)+480.000(Fпч)+128.000(1/2 полосы
		movwf	F_CursorH       ; обзора)/125(шаг перестройки тюнера)
;
;
		call	ScanKey
		call	IndInfo
		
scan	
		movlw	b'10111000'	;
		movwf	LCD_PAGE	;
		call	LCDPage		;
		movlw	b'01000000'	; выбор "0" адреса LCD
		movwf	LCD_ADR
;
		call	LCD_ON		; включить дисплей
;
L1	
		bcf	S_Meter		;
;
		call	TUNE		;
		movf	STEP, w		;
		addwf	DIV_BYTEL, f	;
		btfsc	STATUS, Z	;
		incf	DIV_BYTEH, f	;
;
		call	ADC		; получаем данные с АЦП	
		movf	LCD_ADR, w	;
		call	Adress		; 
		call	DataToLCD	;
		incf	LCD_ADR, f	;
		movlw	.128		;
		xorwf	LCD_ADR, w	;
		btfsc	STATUS, Z	;
		goto	CHIP    	;
		goto	L1		;
;
;******************************************************************************
; циклическая перестройка тюнера 
;******************************************************************************
;
TUNE
		bsf	SCL		; формируем сигнал "START"
		nop			;
		bsf	SDA		;
		nop			;
		bcf	SDA		;
		nop			;
		bcf	SCL		;
;
; передаем 5 байт по 8 бит в каждом 
;	
		movlw	.5		; количество байт для передачи
		movwf	COUNTER1	;
		movlw	20h		; номер первого регистра для передачи 
		movwf	FSR		; заносим в указатель
send_byte
		movlw	.8		; количество бит для передачи
		movwf	COUNTER2	;
		movf	INDF, w		; данные из регистра по адресу в FSR (0Сh)
		movwf	TEMP		; заносим в регистр для передачи
send_bit
		bsf	SDA		; здесь передаем 1 байт последовательно
		btfss	TEMP, 7		; бит за битом
		bcf	SDA		; каждый бит стробируется сигналом SCL
		bsf	SCL		;
		rlf	TEMP, f		;
		bcf	SCL		;
		decfsz	COUNTER2, f	;
		goto	send_bit	; ===
;
		bsf	SDA		; здесь должен быть сигнал
		nop			;
		bsf	SCL		; подтверждения от "приемника"
		nop			;	
		bcf	SCL		; игнорируем его
;
		incf	FSR, f		; перемещаемся к следующему
		decfsz	COUNTER1, f	; регистру для передачи 
		goto	send_byte	; уменьшаем счетчик общего кол-ва регистров
;
		bcf	SDA		; здесь формируем сигнал "STOP"
		nop			;
		bsf	SCL		;
		nop			;
		bsf	SDA		; ===
;
		bcf	SDA		; обязательно для
		bcf	SCL		; тюнера LG (Sat ?)
;
		return
;
;******************************************************************************
; проверка состояния кнопок
;******************************************************************************
;
ScanKey
		movlw	b'11111111'	; проверяем нажата ли вообще какая-нибудь кнопка
		xorwf	portB, w	; (сделано для того чтобы ускорить процесс обработки
		btfsc	STATUS, Z	; состояния кнопок)
		return
;
		btfsc	Control2, 7
		goto	SK2
		btfsc	Control2, 5
		goto	SK3
;
		btfsc	portB, 0	; кнопка перестройки частоты влево
		goto	SK1
;
		movf	STEP, w
		subwf	StartBandL, f
		btfss	STATUS, C
		decf	StartBandH, f
;
		movlw	.2
		subwf	FreqInd4, f
		movlw	0xFE
		xorwf	FreqInd4, w
		btfss	STATUS, Z
		return
;
		movlw	0x0A
		addwf	FreqInd4, f		
		decf	FreqInd3, f
		movlw	0xFF
		xorwf	FreqInd3, w
		btfss	STATUS, Z
		return
;
		movlw	0x0A
		addwf	FreqInd3, f		
		decf	FreqInd2, f
		movlw	0xFF
		xorwf	FreqInd2, w
		btfss	STATUS, Z
		return
;
		movlw	0x0A
		addwf	FreqInd2, f		
		decf	FreqInd1, f		
;
		return
SK1
		btfsc	portB, 1	; кнопка перестройки частоты вправо
		goto	SK2
;
		movf	STEP, w
		addwf	StartBandL, f
		btfsc	STATUS, C
		incf	StartBandH, f
;
		;btfsc	COUNTER3, 7
		;call	C_Freq
;
		movlw	.2
		addwf	FreqInd4, f
		movlw	0x0A
		xorwf	FreqInd4, w
		btfss	STATUS, Z

		return
;
		movlw	0x0A
		subwf	FreqInd4, f
		incf	FreqInd3, f
		xorwf	FreqInd3, w
		btfss	STATUS, Z

		return
;
		movlw	0x0A
		subwf	FreqInd3, f
		incf	FreqInd2, f
		xorwf	FreqInd2, w
		btfss	STATUS, Z

		return
;
		movlw	0x0A
		subwf	FreqInd2, f
		incf	FreqInd1, f
;
		return
;
SK2
		btfsc	portB, 2	; кнопка включения/выключения 22k
		goto	SK3
SK22
		btfss	portB, 2
		goto	SK22
		btfsc	F22k
		goto	$+4	
		bsf	F22k
		bsf	F22Ctrl
		return
;
		bcf	F22k
		bcf	F22Ctrl
;
		return
;
SK3
		btfsc	portB, 3	; кнопка переключения H/V
		goto	SK4
;
SK33
		btfss	portB, 3
		goto	SK33
		btfsc	HorVer
		goto	$+5
		bsf	HorVer
		movlw	0x0B
		movwf	H_V
		return
		bcf	HorVer
		movlw	0x0A
		movwf	H_V
;
		return
;
SK4
		btfsc	portB, 4	; кнопка включения индикации "прямой" частоты С-диапазона
		goto	SK5
;
SK44
		btfss	portB, 4
		goto	SK44
;
		btfsc	Control2, 7
		goto	$+3
		bsf	Control2, 7
		goto	C_Freq
		bcf	Control2, 7	
;
C_Freq
		movlw	0x05		; 5
		movwf	F_LNB1
		movlw	0x01		; 1
		movwf	F_LNB2
		movlw	0x05		; 5
		movwf	F_LNB3
		movlw	0x00		; 0
		movwf	F_LNB4
;
		movf	F_LNB4, w
		movwf	TEMP
		movf	FreqInd4, w
		subwf	TEMP, f
		btfss	STATUS, C
		call	C_F4
		movf	TEMP, w
		movwf	C_Freq4
;
		movf	F_LNB3, w
		movwf	TEMP
		movf	FreqInd3, w
		subwf	TEMP, f
		btfss	STATUS, C
		call	C_F3
		movf	TEMP, w
		movwf	C_Freq3
;
		movf	F_LNB2, w
		movwf	TEMP
		movf	FreqInd2, w
		subwf	TEMP, f
		btfss	STATUS, C
		call	C_F2
		movf	TEMP, w
		movwf	C_Freq2
;
		movf	F_LNB1, w
		movwf	TEMP
		movf	FreqInd1, w
		subwf	TEMP, f
		movf	TEMP, w
		movwf	C_Freq1
		return
;
C_F4
		movlw	0x0A
		addwf	TEMP, f
		decf	F_LNB3, f
		btfsc	STATUS, C
		return
		addwf	F_LNB3, f
		return
;
C_F3
		movlw	0x0A
		addwf	TEMP, f
		decf	F_LNB2, f
		btfsc	STATUS, C
		return
		addwf	F_LNB2, f
		return
;
C_F2
		movlw	0x0A
		addwf	TEMP, f
		decf	F_LNB1, f
		return
;
SK5
		btfsc	portB, 5	; кнопка включения индикации "прямой" частоты Ku-диапазона
		return
;
SK55
		btfss	portB, 5
		goto	SK55
;
		btfsc	Control2, 5
		goto	$+3
		bsf	Control2, 5
		goto	Ku_Freq
		bcf	Control2, 5
;
Ku_Freq
		btfsc	F22Ctrl
		goto	KF1
;
		movlw	0x00		; 0
		movwf	Ku_Freq0
		movlw	0x09		; 9
		movwf	Ku_Freq1
		movlw	0x07		; 7
		movwf	Ku_Freq2
		movlw	0x05		; 5
		movwf	Ku_Freq3
		movlw	0x00		; 0
		movwf	Ku_Freq4
		goto	KF2		
KF1
		movlw	0x01		; 1
		movwf	Ku_Freq0
		movlw	0x00		; 0
		movwf	Ku_Freq1
		movlw	0x06		; 6
		movwf	Ku_Freq2
		movlw	0x06		; 0
		movwf	Ku_Freq3
		movlw	0x00		; 0
		movwf	Ku_Freq4
KF2
		movf	FreqInd4, w
		addwf	Ku_Freq4, f
;
		movf	FreqInd3, w
		addwf	Ku_Freq3, f
		movlw	0x0A
		subwf	Ku_Freq3, w
		btfss	STATUS, C
		goto	$+3
		incf	Ku_Freq2, f
		movwf	Ku_Freq3
;
		movf	FreqInd2, w
		addwf	Ku_Freq2, f
		movlw	0x0A
		subwf	Ku_Freq2, w
		btfss	STATUS, C
		goto	$+3
		incf	Ku_Freq1, f
		movwf	Ku_Freq2
;
		movf	FreqInd1, w
		addwf	Ku_Freq1, f
		movlw	0x0A
		subwf	Ku_Freq1, w
		btfss	STATUS, C
		goto	$+3
		incf	Ku_Freq0, f
		movwf	Ku_Freq1
;
		return
;
;******************************************************************************
; вывод информации в верхнюю строку левой половины дисплея
;******************************************************************************
;
IndInfo
		movlw	b'10111000'
		movwf	LCD_PAGE
		call	LCDPage
		movlw	b'01000000'		
		movwf	LCD_ADR
		call	Adress
;
		movf	H_V, w		; "H"
		call	SendChar
;
		movlw	0x0D		; " "
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
;
		btfss	F22Ctrl
		goto	II1
		movlw	0x02		; "2"
		call	SendChar
		movlw	0x02		; "2"
		call	SendChar
		movlw	0x0C		; "k"
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
;
		btfsc	Control2, 5
		goto	$+.12
;
		movlw	0x0D		; " "
		call	SendChar
		goto	II2
;
II1
		movlw	0x0D		; " "
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
;
		btfsc	Control2, 5
		goto	$+3
;
		movlw	0x0D		; " "
		call	SendChar
;
II2
		btfsc	Control2, 5
		goto	$+.25
;
		btfsc	Control2, 7
		goto	$+.12
;
		movf	FreqInd1, w
		call	SendChar
		movf	FreqInd2, w
		call	SendChar
		movf	FreqInd3, w
		call	SendChar
		movf	FreqInd4, w
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
		return
;
		movf	C_Freq1, w
		call	SendChar
		movf	C_Freq2, w
		call	SendChar
		movf	C_Freq3, w
		call	SendChar
		movf	C_Freq4, w
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
		return
;
		movf	Ku_Freq0, w
		call	SendChar
		movf	Ku_Freq1, w
		call	SendChar
		movf	Ku_Freq2, w
		call	SendChar
		movf	Ku_Freq3, w
		call	SendChar
		movf	Ku_Freq4, w
		call	SendChar
		movlw	0x0D		; " "
		call	SendChar
;
		return		
;
;******************************************************************************
; аналого-цифровое преобразование и загрузка регистров результата
;******************************************************************************
;
ADC
		clrf	RESULT1		; очищаем регистры
		clrf	RESULT2		; результата
		clrf	RESULT3		;
		clrf	RESULT4		;
		clrf	RESULT5
		clrf	RESULT6
		clrf	RESULT7
		clrf	RESULT8
		bsf	ADCon0, ADON	; включаем модуль АЦП
		;nop			;
		nop			; небольшая пауза для заряда конденсатора АЦП	
		;nop			;
		bsf	ADCon0, GO	; начинаем преобразование
StByGO
		btfsc	ADCon0, GO	; ожидаем сброса бита GO, т.е.  
		goto	StByGO		; окончания преобразования
;
		bsf	STATUS, RP0
		movf	ADResL, w	;
		clrf	ADResL
		bcf	STATUS, RP0
		movwf	COUNTER1	;
;
		movf	Atten, w      	;
		movwf	COUNTER2	;
L02		
		rrf	COUNTER1, f
		bcf	COUNTER1, 7
		decfsz	COUNTER2, f
		goto	L02
		movlw	0
		xorwf	COUNTER1, w
		btfsc	STATUS, Z
		goto	L03
;	
		movf	COUNTER1, w
L01
		rrf	RESULT1, f
		rrf	RESULT2, f
		rrf	RESULT3, f
		rrf	RESULT4, f
		rrf	RESULT5, f
		rrf	RESULT6, f
		rrf	RESULT7, f
		bsf	RESULT1, 7
		decfsz	COUNTER1, f
		goto	L01
L03
		bsf	RESULT1, 7	; 
		bcf	PIR1, ADIF	;
;
;
;
		movlw	b'00000000'	; вывод рисок на индикатор 
		xorwf	DIV_BYTEL, w	; период 32МГц (каждый раз, когда DIV_BYTEL = 0)
		btfsc	STATUS, Z	;
		comf	RESULT5, f	;
;
;
;
		movf	F_CursorH, w	; сравниваем старший байт курсора со старшим байтом 
		xorwf	DIV_BYTEH, w	; делителя частоты
		btfsc	STATUS, Z	; если равны, то переходим к сравнению
		goto	L04		; младшего байта
		return			;
L04
		movf	F_CursorL, w	; сравниваем младший байт курсора с младшим байтом 
		xorwf	DIV_BYTEL, w	; делителя частоты
		btfss	STATUS, Z	; если равны, то рисуем курсор
		return
;
		bsf	S_Meter		;  
		movlw	b'00110011'	; рисуем курсор - во все регистры
		movwf	RESULT1		; результата заносим b'00110011' -
		movwf	RESULT2		; курсор пунктиром
		movwf	RESULT3		;
		movwf	RESULT4
		movwf	RESULT5
		movwf	RESULT6
		movwf	RESULT7	
;
		movlw	b'01001000'
		movwf	ADCon0
		bsf	ADCon0, ADON
		nop
		bsf	ADCon0, GO
StByGO2
		btfsc	ADCon0, GO
		goto	StByGO2
		bsf	STATUS, RP0
		movf	ADResL, w
		bcf	STATUS, RP0	
		movwf	Gain
		movlw	b'01000000'
		movwf	ADCon0
;	
		;bcf	S_Meter		;		
;
		return

;
;******************************************************************************
; переключение чипов дисплея
;******************************************************************************
;
CHIP
		btfss	CS1
		goto	$+4
		bcf	CS1
		bsf	CS2
		goto	scan
		goto	Start
;
;******************************************************************************
; установка страницы дисплея
;******************************************************************************
;
LCDPage
		bsf	E
		;nop
		movf	LCD_PAGE, w
		movwf	portD
		;nop
		bcf	E		
		return
;
;******************************************************************************
; вывод данных из регистров результата на индикатор
;******************************************************************************
;
DataToLCD
		movlw	b'10111111'
		movwf	LCD_PAGE
		call	LCDPage
		movf	RESULT1, w
		call	ByteToLCD
;
		movlw	b'10111110'
		movwf	LCD_PAGE
		call	LCDPage
		movf	LCD_ADR, w
		call	Adress
		movf	RESULT2, w
		call	ByteToLCD
;
		movlw	b'10111101'
		movwf	LCD_PAGE
		call	LCDPage
		movf	LCD_ADR, w
		call	Adress
		movf	RESULT3, w
		call	ByteToLCD
;
		movlw	b'10111100'
		movwf	LCD_PAGE
		call	LCDPage
		movf	LCD_ADR, w
		call	Adress
		movf	RESULT4, w
		call	ByteToLCD
;
		movlw	b'10111011'
		movwf	LCD_PAGE
		call	LCDPage
		movf	LCD_ADR, w
		call	Adress
		movf	RESULT5, w
		call	ByteToLCD
;
		movlw	b'10111010'
		movwf	LCD_PAGE
		call	LCDPage
		movf	LCD_ADR, w
		call	Adress
		movf	RESULT6, w
		call	ByteToLCD
;
		movlw	b'10111001'
		movwf	LCD_PAGE
		call	LCDPage
		movf	LCD_ADR, w
		call	Adress
		movf	RESULT7, w
		call	ByteToLCD
;
		;movlw	b'10111000'
		;movwf	LCD_PAGE
		;call	LCDPage
		;movf	LCD_ADR, w
		;call	Adress
		;movf	RESULT8, w
		;call	ByteToLCD		

		return
;
;******************************************************************************
; включение дисплея
;******************************************************************************
;
LCD_ON
		bsf	E
		;nop
		movlw	b'00111111'	; включить дисплей
		movwf	portD
		;nop
		bcf	E		
		return
;
;******************************************************************************
; установка адреса на дисплее
;******************************************************************************
;
Adress
		bsf	E
		;nop
		movwf	portD
		;nop
		bcf	E
		return
;
;******************************************************************************
; вывод байта на дисплей
;******************************************************************************
;
ByteToLCD
		bsf	DI
		;nop
		bsf	E
		;nop
		movwf	portD
		;nop
		bcf	E
		;nop
		bcf	DI
;
		return
;
;******************************************************************************
; вывод индикатора уровня сигнала в верхней строке правой половины дисплея
;******************************************************************************
;
IndGain
		bcf	CS1
		bsf	CS2
;
		movlw	b'10111000'	; встаём на нулевую строку 
		movwf	LCD_PAGE	; 
		call	LCDPage		;
		movlw	b'01000000'	; и на нулевой адрес (крайний левый)	
		movwf	LCD_ADR		;
		call	Adress		;
;
		movlw	.54		; сначала очищаем всю строку - по 64-м адресам
		movwf	COUNTER2	; (во всю строку) 
IG2					;
		movlw	0		; заносим "0"
		call	ByteToLCD	; (адреса при этом инкрементируются автоматически!)
		decfsz	COUNTER2, f	;
		goto	IG2		;
		
;
		movlw	b'01000000'	; опять встаём в начало строки	
		call	Adress		;
;
		movlw	0		; проверяем, не равно ли нулю
		xorwf	Gain, w		; значение в регистре "Gain"
		btfsc	STATUS, Z	; если "да", то выводим на индикатор цифрового(!) уровня "00"
		goto	IG6		; и возврат
;
		movf	Gain, w		; если "Gain" > "0"
		movwf	COUNTER1	; заносим его значение в счётчик
		movlw	0
		movwf	TEMP
IG1
		movf	TEMP, w		; желаемый рисунок индикатора (например b'01111110')
		call	ByteToLCD	; повторяем столько раз, каково значение в счётчике, т.е.
		movlw	b'01111110' 
		comf	TEMP, f
		andwf	TEMP, f
		decfsz	COUNTER1, f	; = "Gain"
		goto	IG1		; (адреса при этом инкрементируются автоматически! (свойство дисплея))
;
;
;
		clrf	D_Gain1
		clrf	D_Gain2
		movf	Gain, w
		movwf	COUNTER1
IG3
		incf	D_Gain2, f
		movlw	0x0A
		xorwf	D_Gain2, w
		btfss	STATUS, Z
		goto	$+4
		movlw	0x0A
		subwf	D_Gain2, f
		incf	D_Gain1, f
		decfsz	COUNTER1, f
		goto	IG3
;
		movlw	b'01110110'     ; встаём на 54-й адрес	
		call	Adress		;		
;
		movf	D_Gain1, w	; выводим значение
		call	SendChar	; уровня сигнала
		movf	D_Gain2, w	; в цифровом виде
		call	SendChar	;
;
		bsf	CS1
		bcf	CS2
;
		return
IG6
		movlw	b'01110110'     ; если значение = 0 	
		call	Adress		; встаём на 54-й адрес
		clrf	D_Gain1		; и выводим "00" на дисплее 
		clrf	D_Gain2		; (сделано чтобы исключить "мигание" цифрового уровня сигнала)
		movf	D_Gain1, w	;
		call	SendChar	;
		movf	D_Gain2, w	;
		call	SendChar	;
;
		bsf	CS1
		bcf	CS2
;
		return				
;
;******************************************************************************
;
;******************************************************************************
;
Pause
		movlw	.25
		movwf	COUNTER1
P2
		movlw	.255
		movwf	COUNTER2
P3
		decfsz	COUNTER2, f
		goto	P3
		decfsz	COUNTER1, f
		goto	P2
		return
;
;******************************************************************************
; вывод символа на дисплей из таблицы символов
;******************************************************************************
;
SendChar
		movwf	TEMP
		movlw	.4
		movwf	COUNTER1
		movf	TEMP, w
SC2
		addwf	TEMP, f		
		decfsz	COUNTER1, f
		goto	SC2
;
		movlw	.5
		movwf	COUNTER1
SC1
		movf	TEMP, w
		call	TabSim
		call	ByteToLCD
		incf	TEMP, f
		decfsz	COUNTER1, f
		goto	SC1
		return
;
;******************************************************************************
; таблица символов
;******************************************************************************
;
	org 0x0761
TabSim	
	bsf	PCLATH, 0
	bsf	PCLATH, 1
	bsf	PCLATH, 2
	addwf	PCL, f
;
	retlw	0			; 0x00 - "0"
	retlw	b'00011110'
	retlw	b'00100001'
	retlw	b'00100001'
	retlw	b'00011110'
;
	retlw	0			; 0x05 - "1"
	retlw	0
	retlw	b'00000010'
	retlw	b'00111111'
	retlw	0	
;
	retlw	0			; 0x0A - "2"
	retlw	b'00110010'
	retlw	b'00101001'
	retlw	b'00101001'
	retlw	b'00100110'	
;
	retlw	0			; 0x0F - "3"
	retlw	b'00100001'
	retlw	b'00100001'
	retlw	b'00100101'
	retlw	b'00011010'
;
	retlw	0			; 0x14 - "4"
	retlw	b'00000111'
	retlw	b'00001000'
	retlw	b'00001000'
	retlw	b'00111111'
;
	retlw	0			; 0x19 - "5"
	retlw	b'00100111'
	retlw	b'00100101'
	retlw	b'00100101'
	retlw	b'00011001'
;
	retlw	0			; 0x1E - "6"
	retlw	b'00011110'
	retlw	b'00100101'
	retlw	b'00100101'
	retlw	b'00011000'
;
	retlw	0			; 0x23 - "7"
	retlw	b'00100001'
	retlw	b'00010001'
	retlw	b'00001001'
	retlw	b'00000111'
;
	retlw	0			; 0x28 - "8"
	retlw	b'00011010'
	retlw	b'00100101'
	retlw	b'00100101'
	retlw	b'00011010'
;
	retlw	0			; 0x2D - "9"
	retlw	b'00000110'
	retlw	b'00101001'
	retlw	b'00101001'
	retlw	b'00011110'
;
	retlw	0			; 0x32 - "H" - 0x0A
	retlw	b'00111111'
	retlw	b'00001000'
	retlw	b'00001000'
	retlw	b'00111111'
;
	retlw	0			; 0x37 - "V" - 0x0B
	retlw	b'00001111'
	retlw	b'00010000'
	retlw	b'00100000'
	retlw	b'00111111'
;
	retlw	0			; 0x3C - "k" - 0x0C
	retlw	b'00111111'
	retlw	b'00011000'
	retlw	b'00100100'
	retlw	b'00000000'
;
	retlw	0			; 0x41 - " " - 0x0D
	retlw	b'00000000'
	retlw	b'00000000'
	retlw	b'00000000'
	retlw	b'00000000'
;
	end

