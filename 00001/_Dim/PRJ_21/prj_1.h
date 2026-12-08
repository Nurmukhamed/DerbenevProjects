;декодер NRZ    
SC		EQU	7AH		;младший байт синхро-слова
TEMP1		EQU	25H
COUNT_PATTERN	EQU	26H		;счетчик числа несовпадений при сравнении слов и ЛЗ
COUNT_BITS	EQU	27H		;счетчик битов в цикле чтения данных
COUNT_CW	EQU	28H		;счетчик слов в цикле чтения данных
COUNT_TICKS	EQU	29H		; счетчик "тиков"

NRZ_FLAGS	EQU	2AH		; побитно доступный регистр флагов декодера
INCOMING_BIT	REG	NRZ_FLAGS.0	; входящий бит
F_IB		REG	NRZ_FLAGS.1	; пришел бит
NRZ_TICK	REG	NRZ_FLAGS.2	; значение бита в прошлом цикле
F_PREAMBULE	REG	NRZ_FLAGS.3	;детектирована преамбула
F_BATCH		REG	NRZ_FLAGS.4	;детектировано синхрослово, читаем данные
F_CW		REG	NRZ_FLAGS.5	;считано слово данных, размещено в буфере
NRZ_INV		REG	NRZ_FLAGS.6	;0-не инвертируем входящий бит, 1-инвертируем

;** регистры флагов для IIC шины
I2C_FLAGS	EQU	02BH
I2C_ACK		REG	I2C_FLAGS.0	;принят Acknowledge
I2C_START	REG	I2C_FLAGS.1	;принят старт
I2C_STOP	REG	I2C_FLAGS.2	;принят стоп
I2C_BUSY	REG	I2C_FLAGS.3	;шина занята
SDA_HIGH	REG	I2C_FLAGS.4	;линия SDA была в "HIGH"
I2C_WA		REG	I2C_FLAGS.5	;ожидание ACK
I2C_STACK_FULL	REG	I2C_FLAGS.6	;стек I2C заполнен
I2C_TIME_OUT	REG	I2C_FLAGS.7	;Time_Out in byte read - TIME3 value 

I2C_COMFLAGS	EQU	02CH
I2C_READ	REG	I2C_COMFLAGS.0	;чтение из устройства
I2C_FAULT	REG	I2C_COMFLAGS.1	;ошибка освобождения шины
I2C_NO_ACK	REG	I2C_COMFLAGS.2	;

STACK_I2C	EQU	48H	;стек I2C - начало -  MSB
TOP_I2C		EQU	4AH	;стек I2C - вершина - MSB
POINTER_I2C	EQU	4CH	;стек I2C - pointer - MSB


;*** МОНИТОР RS-232 *******************
;** определение регистров пользователя

FLAGS		EQU	  20H		;программные флаги:
BUFFER_R0_FULL	REG	  FLAGS.0	;буфер 0 приема заполнен
BUFFER_R1_FULL	REG	  FLAGS.1	;буфер 1 приема заполнен
RESET_BY_TI	REG	  FLAGS.2	;ожидание прерывания передатчика 0
AUTOBAUD	REG	  FLAGS.3	;auto baud rate detection on
TEMP_BIT	REG	  FLAGS.4	;for temporary saving bit

DISP_TYPE	EQU	  21H	;тип отображения на дисплей числа,
				;эта переменная должна быть доступна побитно
TIME1		EQU	  22H	;посекундно декрементируется до 0
TIME2		EQU	  23H	;дкрементируется до 0 с периодом ~ 0.1 s.
TIME3		EQU	  24H	;

CNT0_MAX	EQU	  30H	;перезагружаемые значения для счетчиков CNT
CNT1_MAX	EQU	  31H
CNT2_MAX	EQU	  32H
CNT3_MAX	EQU	  33H
REFRESH_L	EQU	  34H	;частота перезагрузки таймера 
REFRESH_H	EQU	  35H	;частота перезагрузки таймера 

;** системные переменные 

CNT0		EQU	  36H	;делители для  INT TF0
CNT1		EQU	  37H
CNT2		EQU	  38H
CNT3		EQU	  39H
KEY_PRESS_DELAY EQU	  3AH
KEYCODE		EQU	  3BH	;код нажатой клавиши
SPEED_R		EQU	  3CH	;условная скорость приема
SPEED_T		EQU	  3DH	;условная скорость передачи
BRIGHT		EQU	  3FH	;яркость дисплея

VPOINTER0	EQU	  40H	;текущий адрес(MSB)принятого байта линии 0 
VPOINTER1	EQU	  42H	;текущий адрес(MSB)принятого байта линии 1
POINTER0	EQU	  44H	;текущий адрес(MSB)принятого байта линии 0 
POINTER1	EQU	  46H	;текущий адрес(MSB)принятого байта линии 1

BUFFER1		EQU	  50H	;буфер глубиной #16
BUFFER2		EQU	  60H	;буфер глубиной #16 
DLL		EQU	  70H	;линия задержки
DLL2		EQU	  74H

;** ...и констант ********************

;
MAX_TRANSMIT_ITEM	EQU	09H
MIN_TRANSMIT_ITEM	EQU	02H
MAX_RECEIVE_ITEM	EQU	0CH
MIN_RECEIVE_ITEM	EQU	01H
DATA_BLOCK1		EQU	03H
PAGE1			EQU	03H

CT0_ITEM_high_L		EQU	80H
CT0_ITEM_high_H		EQU	7FH

;for 14.318181 MHz
;for 24,000,000
;for 30,000,000
;                                      30    24    14
CT0_ITEM_2400_L		EQU	05EH ;0F6H ;05EH ;006H
CT0_ITEM_2400_H		EQU	0FEH ;0FDH ;0FEH ;0FFH
CT0_ITEM_1200_L		EQU	0BDH ;0EDH ;0BDH ;00DH
CT0_ITEM_1200_H		EQU	0FCH ;0FBH ;0FCH ;0FEH
CT0_ITEM_0512_L		EQU	05DH ;075H ;05DH ;071H
CT0_ITEM_0512_H		EQU	0F8H ;0F6H ;0F8H ;0FBH

DL_LENGTH		EQU	04H	;;длина ЛЗ в байтах
ERROR_LEVEL		EQU	02H	;порог принятия решения для определения преамбулы
ERROR_LEVEL2		EQU	04H	;порог принятия решения для определения синхрослова

SC1			EQU	7CD215D8H ;1BA84B3EH 	;синхрослово

STACK_R0		EQU	0001H 	;стек приемника 0 - начало
STACK_R1		EQU	0801H	;стек приемника 1 - начало
TOP_R0			EQU	0800H	;стек приемника 0 - вершина
TOP_R1			EQU	1000H	;стек приемника 1 - вершина
SIZE_OF_BUFFER0		EQU	0800H
SIZE_OF_BUFFER1		EQU	0800H


;** значения для соотв. скоростей ****
;** приема-передачи порта 1 в TH1 ****
;** кварц 14.318 MHz, SMOD=0, CKCON.4=0/1

S150	EQU	7  	;CKCON.4=0
S300	EQU	132	;CKCON.4=0
S600	EQU	70	;CKCON.4=1
S1200	EQU	163	;CKCON.4=1
S2400	EQU	209	;CKCON.4=1
S4800	EQU	233
S9600	EQU	244
S19200	EQU	250
S38400	EQU	253
S57600	EQU	254
S115200 EQU	255

;** значения для соотв. скоростей ****
;** передачи порта 0 в RCAP2H/L ******
;** кварц 14.318 MHz

SH1200   EQU	 65163
SH2400   EQU	 65350
SH4800   EQU	 65443
SH9600   EQU	 65489
SH19200  EQU	 65513
SH38400	 EQU	 65516	;24,000 kHz, it was 65524 for 14,318 kHz
SH57600	 EQU	 65528
SH115200 EQU	 65529  ;65532

;** определяем адреса видеопамяти ****
;** MLED - Character RAM, ************
;** FLED - Flash RAM, ****************
;** CWRD - Control Word Register *****
;** UDCA - UDC Address Register ******
;** UDCR - UDC RAM *******************

MLED0		EQU	8038H
MLED1		EQU	8039H
MLED2		EQU	803AH
MLED3		EQU	803BH
MLED4		EQU	803CH
MLED5		EQU	803DH
MLED6		EQU	803EH
MLED7		EQU	803FH

FLED0		EQU	8000H
FLED1		EQU	8001H
FLED2		EQU	8002H
FLED3		EQU	8003H
FLED4		EQU	8004H
FLED5		EQU	8005H
FLED6		EQU	8006H
FLED7		EQU	8007H

UDCR0		EQU	8028H
UDCR1		EQU	8029H
UDCR2		EQU	802AH
UDCR3		EQU	802BH
UDCR4		EQU	802CH
UDCR5		EQU	802DH
UDCR6		EQU	802EH
UDCR7		EQU	802FH

CWRD		EQU	8030H
UDCA		EQU	8020H

	.CHIP 8052
;**************************************
;** описание символических имен *******
;** регистров специальных функций *****
;** DS80C320 **************************
;**************************************

DPL1	REG	84H
DPH1	REG	85H
DPS	REG	86H

CKCON   REG	8EH
EXIF	REG	91H
SCON1   REG	0C0H
SBUF1   REG	0C1H
TA	REG	0C7H
WDCON   REG	0D0H
EIE	REG	0E8H
EIP	REG	0F8H

;** отдельные биты ***
;** регистров 80C320**

ES0	REG	0A8H.4
ET2	REG	0A8H.5
ES1	REG	0A8H.6

RI_1:	REG	0C0H.0
TI_1:	REG	0C0H.1
RB8_1:  REG	0C0H.2
TB8_1:  REG	0C0H.3
REN_1:  REG	0C0H.4
SM2_1:  REG	0C0H.5
SM1_1:  REG	0C0H.6
SM0_1:  REG	0C0H.7

RWT:	REG	0D8H.0
EWT:	REG	0D8H.1
WTRF:	REG	0D8H.2
WDIF:	REG	0D8H.3
PFI:	REG	0D8H.4
EPFI:	REG	0D8H.5
POR:	REG	0D8H.6
SMOD_1: REG	0D8H.7

EX2:	REG	0E8H.0
EX3:	REG	0E8H.1
EX4:	REG	0E8H.2
EX5:	REG	0E8H.3
EWDI:	REG	0E8H.4

PX2:	REG	0F8H.0
PX3:	REG	0F8H.1
PX4:	REG	0F8H.2
PX5:	REG	0F8H.3
PWDI:	REG	0F8H.4

;auxillary pins

SCL	REG	P3.5
SDA	REG	P3.4
LED1:	REG	P1.0
LED2:	REG	P1.1
Rx0:	REG	P3.0
Rx1:	REG	P1.2
NRZ_INPUT	REG	P3.0