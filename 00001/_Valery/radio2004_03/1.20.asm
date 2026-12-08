 ;**************************************************************************
 ;                      ПРОГРАММА ЧАСОВ v 1.20
 ;
 ;              Автор: Артём Вакуленко (г. Тюмень)
 ;             e-mail: AV@72.ru
 ;**************************************************************************

            #include <P16F84.inc>
       ORG 0
            goto     PROGRAM
            nop
            nop
            nop
 ; ---------------- Прерывание ------------------

            movwf   W_copy
            movf    STATUS,w
            movwf   STATUS_copy
            movf    FSR,w
            movwf   FSR_copy
            bcf     INTCON,T0IF

            movfw   TIME_SET      ; Настраиваем таймер
            movwf   TMR0
            incf    secondcount,f ; Прибавляем счетчик прерываний
            incf    SB_delay,f    ; Прибавляем счетчик опроса кнопок

            btfsc  FLAGS_2,SND    ; Если должен звучать писк (сработал буд-к
            goto   $+2            ; или сигнал "каждый час"), то инвертируем
            goto   $+6            ; разряд 2 порта В
            movlw  B'00100000'    ; Частота звукового сигнала - 250 Гц
            xorwf  FLAGS_2,f      ; (при TIME_SET=5)
            bcf    PORTB,2
            btfsc  FLAGS_2,RB2
            bsf    PORTB,2

            btfsc  FLAGS_2,IND    ; Если индикация не должна работать,
            goto   IND_yes        ; заносим в регистр DD2 единицы (сегменты
            movlw  B'11111111'    ; индикатора погашены) и выходим из прерывания
            movwf  Indicator
            call   Serial_transmitting
            goto   ENDINT

IND_yes     movfw  PORTA          ; Сохраняем содержимое порта A
            movwf  TEMP
            bcf    PORTA,0        ; Гасим индикатор
            bcf    PORTA,1
            bcf    PORTA,2
            bcf    PORTA,3
            movfw  Fig_pointer    ; Ставим указатель на адрес регистра,
            movwf  FSR            ; содержимое которого надо вывести
            movfw  INDF           ; на индикатор
            call   Table          ; Преобразовываем число в регистре
            movwf  Indicator      ; в 7-сегментный код
            btfss  FLAGS,PT       ; Если нужно - гасим секундные точки
            bsf    Indicator,0

            btfss  TEMP,0         ; Далее проверяем, не выводим ли незначащий ноль
            goto   TRANSMIT       ; в левом разряде
            movfw  Indicator
            andlw  B'11111110'    ; Маскируем разряд точки
            xorlw  B'00000010'    ; Проверяем, не выводим ли код, соответствующий "0"
            btfss  STATUS,Z
            goto   TRANSMIT       ; Если да, то загружаем в DD2 код 11111111b
            clrf   Indicator      ; (индикатор с общим анодом, 
            comf   Indicator,f    ; поэтому "1" соответствует горящему сегменту)
TRANSMIT    call   Serial_transmitting

            btfsc  TEMP,0         ; Зажигаем следующее знакоместо
            bsf    PORTA,3
            btfsc  TEMP,1
            bsf    PORTA,0
            btfsc  TEMP,2
            bsf    PORTA,1
            btfsc  TEMP,3
            bsf    PORTA,2

            decf   Fig_pointer,f  ; Готовим на вывод следующую цифру
            btfss  PORTA,0        ; Если вывели крайнюю правую цифру,
            goto   ENDINT         ; то готовимся выводить крайнюю левую
            movfw  Ind_start
            movwf  Fig_pointer
ENDINT
            movf     FSR_copy,w
            movwf    FSR
            movf     STATUS_copy,w
            movwf    STATUS
            swapf    W_copy,f
            swapf    W_copy,w
            retfie

 ; -------------- Раздел переменных -----------------

sec         equ  H'11' ; Секунды
sec10       equ  H'12' ; Десятки секунд
min         equ  H'13' ; Минуты
min10       equ  H'14' ; Десятки минут
hour        equ  H'15' ; Часы
hour10      equ  H'16' ; Десятки часов
Indicator   equ  H'17' ; 7-сегментный код для загрузки в регистр DD2
Bit_counter equ  H'18' ; Счетчик битов, загруженных в регистр DD2
FLAGS       equ  H'19' ; Различные флаги
FLAGS_2     equ  H'1F'
secondcount equ  H'1A' ; Счётчик переполнений таймера
Fig_pointer equ  H'1B' ; Указатель на выводимую цифру
TEMP        equ  H'1C' ; Для временного сохранения PORTA
Ind_start   equ  H'1D' ; Адрес ячейки, которая первой выводится на индикатор
SB_delay    equ  H'1E' ; Задержка для опроса клавиатуры
STATUS_copy equ  H'21' ; Копии содержимого регистров
W_copy      equ  H'22'
FSR_copy    equ  H'23'
min_al_1    equ  H'24' ; Регистры первого будильника
min10_al_1  equ  H'25'
hour_al_1   equ  H'26'
hour10_al_1 equ  H'27'
min_al_2    equ  H'28' ; Регистры второго будильника
min10_al_2  equ  H'29'
hour_al_2   equ  H'2A'
hour10_al_2 equ  H'2B'
TIME_SET    equ  H'2C' ; Коэффициент коррекции времени
EEP_Ind_3   equ  H'2D' ; Регистры для индикации
EEP_Ind_2   equ  H'2E' ; режима работы с EEPROM
EEP_Ind_1   equ  H'2F'
Alarm_count equ  H'30' ; Счетчик буд-ков для их корректного переключения
IND_seconds equ  H'31' ; Счетчик секунд работы индикации до ее автоматического выкл-ния
SB4_count   equ  H'32' ; Счетчик времени нажатия на кнопку SB4

 ; -------------- Разряды регистра "FLAGS" ----------------

 ; |--------||--------||--------||--------||--------||--------||--------||--------|
 ; |    EH  ||  EH_on ||  T_set ||   Sec  || Al_mode||  Al_on ||  Alarm ||    PT  |
 ; |--------||--------||--------||--------||--------||--------||--------||--------|
 ;     bit 7                                                                 bit 0

PT      equ   0  ; Если "1" - секундные точки должны гореть
Alarm   equ   1  ; Если "1" - первый будильник сработал
Al_on   equ   2  ; Если "1" - первый будильник включен
Al_mode equ   3  ; Если "1" - находимся в режиме работы с первым будильником
Sec     equ   4  ; Если "1" - находимся в режиме индикации секунд
T_set   equ   5  ; Если "1" - режим изменения коэффициента коррекции времени
EH_on   equ   6  ; Если "1" - включен сигнал "каждый час" ("Every Hour")
EH      equ   7  ; Если "1" - сработал сигнал "каждый час"

 ; ------------- Разряды регистра "FLAGS_2" ---------------

 ; |--------||--------||--------||--------||--------||--------||--------||--------|
 ; |   IND  ||   SND  ||   RB2  ||   HL2  ||   HL1  ||Al_mode2|| Al_on2 || Alarm2 |
 ; |--------||--------||--------||--------||--------||--------||--------||--------|
 ;     bit 7                                                                 bit 0

Alarm2   equ   0  ; То же, что и для первого будильника
Al_on2   equ   1
Al_mode2 equ   2
HL1      equ   3  ; "1" означает, что светодиод HL1 должен гореть
HL2      equ   4  ; Аналогично HL2. Эти флаги используются при срабатывании буд-ков
RB2      equ   5  ; Если "1" - на линии RB2 должна быть "1"
SND      equ   6  ; Если "1" - должен звучать писк
IND      equ   7  ; Если "1" - должна работать индикация

 ; ------------- Макрос, прибавляющий минуты ---------------

INC_MIN     macro Reg1_min,Reg2_min

            movfw Reg1_min  ; Если число минут равно 9,
            xorlw 9         ; сбрасываем минуты и прибавляем десятки минут
            BZ    $+3       ; Иначе прибавляем минуты и выходим из макроса
            incf  Reg1_min,f
            goto  Main_loop

            clrf  Reg1_min
            movfw Reg2_min
            xorlw 5         ; Если число десятков минут равно 5,
            BZ    $+3       ; сбрасываем минуты вообще и выходим из макроса
            incf  Reg2_min,f; Иначе прибавляем десятки минут
            goto  Main_loop

            clrf  Reg1_min
            clrf  Reg2_min
            goto  Main_loop
 endm

 ; ------------- Макрос, прибавляющий часы ---------------

INC_HOUR    macro Reg1_hour,Reg2_hour

            movfw Reg1_hour ; Если число часов равно 3, проверяем, не равно ли
            xorlw 3         ; число десятков часов двум. Если равно, сбрасываем
            btfss STATUS,Z  ; часы вообще (переход из 23 часов в 00)
            goto  $+5

            movfw Reg2_hour
            xorlw 2
            BZ    $+D'14'

            movfw Reg1_hour ; Если число часов равно девяти, прибавляем
            xorlw 9         ; десятки часов и сбрасываем единицы
            BZ    $+3       ; Иначе прибавляем единицы часов и выходим из макроса
            incf  Reg1_hour,f
            goto  Main_loop

            clrf  Reg1_hour
            movfw Reg2_hour
            xorlw 2
            BZ    $+3
            incf  Reg2_hour,f
            goto  Main_loop

            clrf  Reg1_hour
            clrf  Reg2_hour
            goto  Main_loop
 endm

 ; ------------- Макрос, убавляющий минуты ---------------

DEC_MIN     macro Reg1_min,Reg2_min
            local DEC_min10,Clr

            movfw Reg1_min   ; Уменьшаем минуты
            xorlw 0
            BZ    DEC_min10
            decf  Reg1_min,f
            goto  Main_loop
DEC_min10   movlw 9          ; Устанавливаем число минут = 9
            movwf Reg1_min   ; и уменьшаем десятки минут
            movfw Reg2_min
            xorlw 0
            BZ    Clr
            decf  Reg2_min,f
            goto  Main_loop
Clr         movlw 5
            movwf Reg2_min
            goto  Main_loop
 endm

 ; ------------- Макрос, убавляющий часы ---------------

DEC_HOUR    macro Reg1_hour,Reg2_hour
            local Set_hour,Clr,If_hour10_1,If_hour10_2,Dec_hour10

            movfw Reg1_hour   ; Уменьшаем часы
            xorlw 0
            BZ    Set_hour
            decf  Reg1_hour,f
            goto  Main_loop
Set_hour    movfw Reg2_hour   ; Если десятки часов равны 0,
            xorlw 0           ; устанавливаем число часов = 3
            btfss STATUS,Z    ; потому что потом десятки часов
            goto  If_hour10_1 ; будут равны 2
            movlw 3
            movwf Reg1_hour
            goto  Dec_hour10
If_hour10_1 movfw Reg2_hour   ; Если десятки часов равны 1,
            xorlw 1           ; устанавливаем число часов = 9
            btfss STATUS,Z
            goto  If_hour10_2
            movlw 9
            movwf Reg1_hour
            goto  Dec_hour10
If_hour10_2 movlw 9           ; Если десятки часов равны 2,
            movwf Reg1_hour   ; устанавливаем число часов = 9
Dec_hour10  movfw Reg2_hour   ; Уменьшаем десятки часов
            xorlw 0
            BZ    Clr
            decf  Reg2_hour,f
            goto  Main_loop
Clr         movlw 2
            movwf Reg2_hour
            goto  Main_loop
 endm

 ; ------------- Макрос для записи в EEPROM ---------------

EE_write    macro    Adress,Data

            movlw Adress
            movwf EEADR
            movfw Data
            movwf EEDATA
            call  Write_to_EEPROM
 endm

 ; ------------- Макрос для чтения из EEPROM ---------------

EE_read     macro    Adress,Destination

            movlw Adress  ; Destination - байт назначения
            movwf EEADR
            call  Read_from_EEPROM
            movfw EEDATA
            movwf Destination
 endm

 ; ------------------- ИНИЦИАЛИЗАЦИЯ ----------------------
PROGRAM
            bsf   STATUS,RP0   ; Банк 1
            clrf  TRISA        ; Весь порт А - на вывод
            movlw B'11110000'  ; RB7..RB4 - на ввод, RB3..RB0 - на вывод
            movwf TRISB
            movlw B'00000011'  ; Режимы работы: деление TMR0 на 16,
            movwf OPTION_REG   ; подтягивающие резисторы включены
            bcf   STATUS,RP0   ; Банк 0

            clrf  TIME_SET
            clrf  FLAGS
            clrf  FLAGS_2
            clrf  sec
            clrf  sec10
            clrf  min
            clrf  min10
            clrf  hour
            clrf  hour10
            clrf  secondcount
            clrf  SB_delay
            clrf  Bit_counter
            clrf  Alarm_count
            clrf  IND_seconds
            clrf  PORTB
            clrf  SB4_count

            movlw B'00010001'
            movwf PORTA
            movlw H'16'        ; Начинаем индикацию с десятков часов
            movwf Ind_start
            movfw Ind_start
            movwf Fig_pointer
            bsf   FLAGS,PT     ; Изначально точки должны гореть
            bsf   FLAGS_2,HL1  ; При срабатывании буд-ка св-диоды мигают по-разному

            EE_read 1,TIME_SET ; Считываем значение коэффициента
            movwf   TIME_SET   ; коррекции времени из ячейки 0x01 EEPROM
            movwf   TMR0       ; и инициализируем таймер 0

            EE_read 2,min_al_1   ; Читаем показания обоих
            EE_read 3,min10_al_1 ; будильников из EEPROM
            EE_read 4,hour_al_1
            EE_read 5,hour10_al_1
            EE_read 6,min_al_2
            EE_read 7,min10_al_2
            EE_read 8,hour_al_2
            EE_read 9,hour10_al_2

            movfw  min_al_1     ; Если в регистрах буд-ка
            xorlw  H'11'        ; были числа 0х11, значит,
            btfss  STATUS,Z     ; он был выключен при последней
            bsf    FLAGS,Al_on  ; записи в EEPROM (код 0х11 соответствует
            movfw  min_al_2     ; символу прочерка)
            xorlw  H'11'
            btfss  STATUS,Z
            bsf    FLAGS_2,Al_on2

            bsf    PORTB,3      ; Включаем светодиод HL2, если включен
            btfsc  FLAGS,Al_on  ; хотя бы один из буд-ков
            bcf    PORTB,3
            btfsc  FLAGS_2,Al_on2
            bcf    PORTB,3

            movlw  H'E'         ; Инициализируем регистры для правильной индикации
            movwf  EEP_Ind_1    ; режима работы с EEPROM
            movlw  H'E'         ; Получится, что в двух левых разрядах -
            movwf  EEP_Ind_2    ; символы "Е", в третьем - ничего,
            movlw  H'10'        ; а в правом - содержимое ячейки "TIME_SET"
            movwf  EEP_Ind_3

            bsf    INTCON,T0IE  ; Разрешаем прерывания
            bsf    INTCON,GIE

 ;***********************************************************************
 ;                   ГЛАВНЫЙ ЦИКЛ ПРОГРАММЫ
 ;***********************************************************************

Main_loop

            movfw  SB_delay      ; Счетчик против дребезга прибавляется в прерывании,
            xorlw  D'30'         ; т.е. 250 раз в секунду (при TIME_SET = 5)
            BZ     BUTTONS       ; Т.об., кнопки проверяем порядка 10 раз в секунду

            movfw  secondcount   ; Выключаем звук, если прошло полсекунды
            xorlw  D'125'
            btfsc  STATUS,Z
            bcf    FLAGS_2,SND

            movfw  secondcount   ; Если истекла секунда,
            xorlw  D'250'        ; прибавляем текущее время
            BZ     ADD1s
            goto   Main_loop

 ; ------- ТАБЛИЦА СООТВЕТСТВИЯ ЧИСЛА И 7-СЕГМЕНТНОГО КОДА --------
 ; Прежде чем вызывать эту таблицу, надо содержимое нужной
 ; ячейки перенести в W
 ; После возврата в главный цикл в регистре W будет 7-сегментный код
 ; Нулевой (младший) разряд соответствует секундным точкам

Table
        addwf   PCL,f
        retlw   B'00000010'     ; Цифра 0
        retlw   B'10011110'     ; Цифра 1
        retlw   B'00100100'     ; Цифра 2
        retlw   B'00001100'     ; Цифра 3
        retlw   B'10011000'     ; Цифра 4
        retlw   B'01001000'     ; Цифра 5
        retlw   B'01000000'     ; Цифра 6
        retlw   B'00011110'     ; Цифра 7
        retlw   B'00000000'     ; Цифра 8
        retlw   B'00001000'     ; Цифра 9
        retlw   B'00010000'     ; Цифра A
        retlw   B'11000000'     ; Цифра b
        retlw   B'01100010'     ; Цифра C
        retlw   B'10000100'     ; Цифра d
        retlw   B'01100000'     ; Цифра E
        retlw   B'01110000'     ; Цифра F
        retlw   B'11111110'     ; Пустое место (код 10h)
        retlw   B'11111100'     ; Прочерк (код 11h)

 ; ------------- ОБРАБОТКА НАЖАТИЙ НА КНОПКИ -------------

BUTTONS
            clrf   SB_delay       ; Сбрасываем счетчик против дребезга кнопок

            btfsc  FLAGS,Alarm    ; При срабатывании буд-ка мигаем светодиодами и,
            goto   Turn_off_al_and_blink ; если нажата кнопка SB4,
            btfsc  FLAGS_2,Alarm2        ; прекращаем его работу
            goto   Turn_off_al_and_blink

            btfsc  FLAGS,Al_mode  ; Если работаем с одним из будильников,
            goto   BUTTONS_al     ; у кнопок другие функции
            btfsc  FLAGS_2,Al_mode2
            goto   BUTTONS_al

            btfsc  FLAGS,T_set    ; Если работаем с EEPROM,
            goto   BUTTONS_EE     ; у кнопок третьи функции

            movfw  PORTB          ; Опрашиваем кнопки, если
            andlw  B'11110000'    ; находимся в обычном режиме
            xorlw  B'11100000'    ; SB1 ?
            BZ     ADDh_button    ; Да, прибавляем часы
            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'11010000'    ; SB2 ?
            BZ     ADDmin_button  ; Да, прибавляем минуты
            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'10110000'    ; SB3 ?
            BZ     Show_alarm     ; Да, входим в режим работы с будильниками
            movfw  PORTB          ; и коэффициентом коррекции времени
            andlw  B'11110000'
            xorlw  B'01100000'    ; SB1 + SB4 ?
            BZ     DECh_button    ; Да, убавляем часы текущего времени
            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'01010000'    ; SB2 + SB4 ?
            BZ     DECmin_button  ; Да, убавляем минуты текущего времени
            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'00110000'    ; SB3 + SB4 ?
            BZ     EH_on_off      ; Да, включаем-выключаем сигнал "каждый час"

            movfw  SB4_count      ; Если кнопка SB4 нажата в течение 3 секунд,
            xorlw  3              ; выводим на индикатор время в формате ММ:СС
            BZ     Show_seconds

            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'01110000'    ; SB4 ?
            BZ     Turn_on_ind    ; Да, включаем индикатор
            goto   Main_loop

BUTTONS_al
            clrf   IND_seconds     ; Сбрасываем счетчик времени работы индикации
            clrf   SB4_count       ; Сбрасываем счетчик времени нажатия на SB4
            movfw  PORTB
            andlw  B'11110000'     ; SB1 ?
            xorlw  B'11100000'     ; Да, прибавляем часы одного из будильников
            BZ     Inc_hour_al
            movfw  PORTB
            andlw  B'11110000'     ; SB2 ?
            xorlw  B'11010000'     ; Да, прибавляем минуты одного из будильников
            BZ     Inc_min_al
            movfw  PORTB
            andlw  B'11110000'     ; SB3 ?
            xorlw  B'10110000'     ; Да, переходим к другому буд-ку или к изменению
            BZ     Show_alarm      ; коэффициента коррекции времени
            movfw  PORTB
            andlw  B'11110000'     ; SB4 ?
            xorlw  B'01110000'     ; Да, включаем или выключаем буд-к,
            BZ     Alarm_on_off    ; с которым работаем
            goto   Main_loop

BUTTONS_EE
            clrf   IND_seconds     ; Сбрасываем счетчик времени работы индикации
            clrf   SB4_count       ; Сбрасываем счетчик времени нажатия на SB4
            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'11100000'     ; SB1 ?
            BZ     Time_set_inc    ; Да, прибавляем коэфф-т коррекции времени
            movfw  PORTB
            andlw  B'11110000'
            xorlw  B'11010000'     ; SB2 ?
            BZ     Time_set_dec    ; Да, убавляем коэфф-т коррекции времени
            movfw  PORTB
            andlw  B'11110000'     ; SB3 ?
            xorlw  B'10110000'     ; Да, выходим в нормальный режим
            BZ     Show_alarm
            goto   Main_loop

 ; ------------ Здесь начинаются функции кнопок ---------------

 ; **** Если сработал буд-к, нажатие на любую кнопку выключает звук ****
Turn_off_al_and_blink

            movlw  B'00011000'  ; Переключаем светодиоды
            xorwf  FLAGS_2,f    ; Когда минута работы буд-ка истечет,
            bsf    PORTA,4      ; правильное свечение восстановится
            bsf    PORTB,3      ; в подпрограммах "Alarm_check"
            btfsc  FLAGS_2,HL1
            bcf    PORTA,4
            btfsc  FLAGS_2,HL2
            bcf    PORTB,3
            clrf   IND_seconds  ; Сбрасываем счетчик времени работы индикации

            btfss  PORTB,7
            bcf    FLAGS,Alarm
            btfss  PORTB,7
            bcf    FLAGS_2,Alarm2
            btfss  PORTB,7      ; Если буд-к был выключен кнопкой SB4,
            call   LEDs_correct ; восстанавливаем правильное свечение светодиодов
            movlw  D'200'       ; Устанавливаем задержку реакции на нажатия кнопок
            movwf  SB_delay     ; Она составит (256-200)+30=86, чтобы
            goto   Main_loop    ; светодиоды мигали почаще

 ; *********** Включаем индикатор ***********

Turn_on_ind
            bsf    FLAGS_2,IND
            clrf   IND_seconds
            movlw  D'50'        ; Устанавливаем задержку реакции на нажатия кнопок
            movwf  SB_delay
            goto   Main_loop

 ; *********** Вкл./выкл. будильники ***********
Alarm_on_off

            btfsc  FLAGS,Al_mode  ; Определяем, с которым из буд-ков
            goto   Alarm_1        ; работаем сейчас
            btfsc  FLAGS_2,Al_mode2
            goto   Alarm_2
            goto   Main_loop

Alarm_1
            movlw  B'00000100'    ; Инвертируем флажок "Al_on" первого буд-ка
            xorwf  FLAGS,f        ; Если таким образом мы включили буд-к,
            btfss  FLAGS,Al_on    ; заносим нули в его регистры
            goto   Alarm_1_off    ; Иначе заносим туда коды 0x11 (символ прочерка)
            movlw  0
            movwf  min_al_1
            movwf  min10_al_1
            movwf  hour_al_1
            movwf  hour10_al_1
            goto   Go_back
Alarm_1_off
            movlw  H'11'
            movwf  min_al_1
            movwf  min10_al_1
            movwf  hour_al_1
            movwf  hour10_al_1
            goto   Go_back

Alarm_2
            movlw  B'00000010'    ; То же самое для второго буд-ка
            xorwf  FLAGS_2,f
            btfss  FLAGS_2,Al_on2
            goto   Alarm_2_off
            movlw  0
            movwf  min_al_2
            movwf  min10_al_2
            movwf  hour_al_2
            movwf  hour10_al_2
            goto   Go_back
Alarm_2_off
            movlw  H'11'
            movwf  min_al_2
            movwf  min10_al_2
            movwf  hour_al_2
            movwf  hour10_al_2
            goto   Go_back

Go_back
            bsf    PORTB,3      ; Включаем светодиод, если хотя бы
            btfsc  FLAGS,Al_on  ; один из буд-ков был только что включен
            bcf    PORTB,3
            btfsc  FLAGS_2,Al_on2
            bcf    PORTB,3
            movlw  D'50'        ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            clrf   IND_seconds  ; Сбрасываем счетчик времени работы индикации
            goto   Main_loop

 ; ******** Режим работы с будильником ********
Show_alarm

            clrf   IND_seconds ; Сбрасываем счетчик времени работы индикации
            movfw  Alarm_count ; Определяем, какой буд-к нужно
            xorlw  0           ; вывести на индикатор
            BZ     Show_alarm_1
            movfw  Alarm_count
            xorlw  1
            BZ     Show_alarm_2
            movfw  Alarm_count
            xorlw  2
            BZ     EEPROM_mode
            movfw  Alarm_count
            xorlw  3
            BZ     Normal_mode

Show_alarm_1
            movlw  H'27'
            movwf  Ind_start   ; Выводим на индикатор регистры первого буд-ка
            movlw  B'00001000' ; Инвертируем флажок "Al_mode"
            xorwf  FLAGS,f
            bsf    FLAGS,PT    ; Зажигаем секундные точки
            movlw  D'50'       ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            incf   Alarm_count,f ; В следующий раз на индикатор выведем 2-й буд-к
            goto   Main_loop

Show_alarm_2
            bcf    FLAGS,Al_mode
            movlw  H'2B'       ; Аналогично второй буд-к
            movwf  Ind_start
            movlw  B'00000100'
            xorwf  FLAGS_2,f
            bcf    FLAGS,PT    ; Гасим секундные точки
            movlw  D'50'
            movwf  SB_delay
            incf   Alarm_count,f ; В следующий раз на индикатор выведем
            goto   Main_loop     ; текущее время

EEPROM_mode
            bcf    FLAGS_2,Al_mode2
            movlw  H'2F'       ; Так в правом разряде индикатора будет
            movwf  Ind_start   ; содержимое ячейки "TIME_SET" (адрес 2Ch)
            movlw  B'00100000' ; Инвертируем флажок "T_set"
            xorwf  FLAGS,f
            movlw  D'50'       ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            incf   Alarm_count,f ; В следующий раз на индикатор выведем
            goto   Main_loop     ; текущее время

Normal_mode
            bcf    FLAGS,T_set
            movlw  H'16'       ; Выходим в нормальный режим
            movwf  Ind_start
            movlw  D'50'       ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            clrf   Alarm_count

            bcf       INTCON,GIE   ; Для правильной записи запрещаем все прерывания
            EE_write  2,min_al_1   ; Записываем показания
            call      WAIT         ; обоих будильников
            EE_write  3,min10_al_1 ; в EEPROM:
            call      WAIT         ; первый буд-к по адресам 0х02-0х05,
            EE_write  4,hour_al_1  ; второй буд-к по адресам 0х06-0х09
            call      WAIT
            EE_write  5,hour10_al_1
            call      WAIT
            EE_write  6,min_al_2
            call      WAIT
            EE_write  7,min10_al_2
            call      WAIT
            EE_write  8,hour_al_2
            call      WAIT
            EE_write  9,hour10_al_2
            call      WAIT
            EE_write  1,TIME_SET   ; Записываем коэфф-т коррекции
            call      WAIT         ; времени в EEPROM по адресу 0х01
            bsf       INTCON,GIE   ; Разрешаем прерывания

            goto   Main_loop

 ; ****** Вкл./выкл. сигнал "каждый час" ******
EH_on_off

            bsf    PORTA,4
            movlw  B'01000000'
            xorwf  FLAGS,f     ; Инвертируем флажок "EH_on"
            btfsc  FLAGS,EH_on ; Если так мы включили сигнал "Каждый час",
            bcf    PORTA,4     ; то зажигаем светодиод HL1
            movlw  D'50'       ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            clrf   IND_seconds ; Сбрасываем счетчик времени работы индикации
            goto   Main_loop

 ; ********** Режим индикации секунд **********
Show_seconds

            clrf   SB4_count   ; Сбрасываем счетчик времени нажатия на SB4
            clrf   IND_seconds ; Сбрасываем счетчик времени работы индикации
            btfsc  FLAGS,Sec   ; Если на индикаторе уже секунды (ММ:СС),
            goto   Show_hour   ; возвращаемся к нормальный показаниям (ЧЧ:ММ)
            movlw  H'14'       ; Иначе указываем, что регистр десятков минут
            movwf  Ind_start   ; должен первым выводиться на индикатор
            bsf    FLAGS,Sec
            movlw  D'50'       ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            goto   Main_loop
Show_hour
            movlw  H'16'
            movwf  Ind_start
            bcf    FLAGS,Sec
            movlw  D'50'       ; Устанавливаем задержку реакции на нажатие кнопок
            movwf  SB_delay
            goto   Main_loop

 ; ************** Прибавляем минуты текущего времени **************

ADDmin_button
            clrf    IND_seconds ; Сбрасываем счетчик времени работы индикации
            clrf    sec
            clrf    sec10
            INC_MIN min,min10
            goto    Main_loop

 ; ************** Прибавляем часы текущего времени **************

ADDh_button
            clrf     IND_seconds ; Сбрасываем счетчик времени работы индикации
            clrf     sec
            clrf     sec10
            INC_HOUR hour,hour10
            goto     Main_loop

 ; ************** Убавляем минуты текущего времени **************

DECmin_button
            clrf    sec
            clrf    sec10
            DEC_MIN min,min10
            clrf    SB4_count   ; Сбрасываем счетчик времени нажатия на SB4
            clrf    IND_seconds ; Сбрасываем счетчик времени работы индикации
            goto    Main_loop

 ; ************** Убавляем часы текущего времени **************

DECh_button
            clrf     sec
            clrf     sec10
            DEC_HOUR hour,hour10
            clrf     SB4_count   ; Сбрасываем счетчик времени нажатия на SB4
            clrf     IND_seconds ; Сбрасываем счетчик времени работы индикации
            goto     Main_loop

 ; ------------ Здесь начинается отсчет времени ---------------

ADD1s
            btfsc FLAGS,EH     ; Сбрасываем сигнал "каждый час",
            bcf   FLAGS,EH     ; чтобы он прозвучал только 1 раз
            movfw sec          ; Прибавляем секунды
            xorlw 9
            BZ    ADD10s
            incf  sec,f
            goto  Point  
ADD10s
            clrf  sec          ; Прибавляем десятки секунд
            movfw sec10
            xorlw 5
            BZ    ADDmin
            incf  sec10,f
            goto  Point   
ADDmin
            clrf  IND_seconds  ; Сбрасываем счетчик времени работы индикации
            clrf  sec10        ; Прибавляем минуты
            movfw min
            xorlw 9
            BZ    ADD10min
            incf  min,f
            call  Alarm_check_1 ; Проверим будильники раз в минуту
            call  Alarm_check_2
            goto  Point
ADD10min
            clrf  IND_seconds  ; Сбрасываем счетчик времени работы индикации
            clrf  min          ; Прибавляем десятки минут
            movfw min10
            xorlw 5
            BZ    ADDh
            incf  min10,f
            call  Alarm_check_1 ; Проверим будильники раз в минуту
            call  Alarm_check_2
            goto  Point
ADDh
            clrf  min10        ; Прибавляем часы 
            clrf  IND_seconds  ; Сбрасываем счетчик времени работы индикации
            movfw hour
            xorlw 3            ; Если число часов равно 3, проверяем, не равно
            BZ    proverka     ; ли число десятков часов двум
Vozvrat     movfw hour         ; Если равно, сбрасываем все (переход из 23 в 00)
            xorlw D'9'
            BZ    ADD10h
            incf  hour,f
            btfsc FLAGS,EH_on  ; Активизируем сигнал "каждый час",
            bsf   FLAGS,EH     ; если он включен
            call  Alarm_check_1 ; Проверим будильники
            call  Alarm_check_2
            goto  Point
ADD10h
            clrf  IND_seconds  ; Сбрасываем счетчик времени работы индикации
            clrf  hour
            movfw hour10
            xorlw 2
            BZ    SBROS
            incf  hour10,f
            btfsc FLAGS,EH_on     ; Активизируем сигнал "каждый час",
            bsf   FLAGS,EH        ; если он включен
            call  Alarm_check_1   ; Проверим будильники
            call  Alarm_check_2
            goto  Point

SBROS       clrf  hour            ; Сбрасываем всё, если прошли сутки
            clrf  hour10
            btfsc FLAGS,EH_on     ; Активизируем сигнал "каждый час",
            bsf   FLAGS,EH        ; если он включен
            call  Alarm_check_1   ; Проверим будильники
            call  Alarm_check_2
Point
            incf  IND_seconds,f
            movfw IND_seconds  ; Индикация автоматически отключается через
            xorlw D'10'        ; 10 секунд после последнего нажатия на кнопки
            btfsc STATUS,Z
            bcf   FLAGS_2,IND

            btfsc FLAGS,Alarm  ; Прерывистый звуковой сигнал,
            bsf   FLAGS_2,SND  ; если сработал один из будильников
            btfsc FLAGS_2,Alarm2
            bsf   FLAGS_2,SND
            btfsc FLAGS,EH     ; Писк, если сработал
            bsf   FLAGS_2,SND  ; сигнал "каждый час"

            btfsc FLAGS,Al_mode   ; Если не работаем ни с одним из буд-ков,
            goto  CLR             ; инвертируем флажок PT, т.е. гасим/зажигаем
            btfsc FLAGS_2,Al_mode2; секундные точки
            goto  CLR
            movlw B'00000001'
            xorwf FLAGS,f
CLR         clrf  secondcount ; Сбрасываем счетчик прерываний
            btfss PORTB,7     ; Если нажата кнопка SB4,
            incf  SB4_count,f ; увеличиваем счетчик времени нажатия
            goto  Main_loop

proverka    movfw hour10
            xorlw D'2'
            BZ    SBROS
            goto  Vozvrat

 ; ----------- Здесь изменяется время установки будильника ------------

Inc_min_al
            clrf       IND_seconds    ; Сбрасываем счетчик времени работы индикации
            btfsc      FLAGS,Al_mode  ; Определяем, с каким из буд-ков работаем
            goto       $+2
            goto       Inc_min_al_2

            btfss      FLAGS,Al_on    ; Изменяем время буд-ка только если он включен
            goto       Main_loop
            INC_MIN    min_al_1,min10_al_1
            goto       Main_loop
Inc_min_al_2
            btfss      FLAGS_2,Al_on2
            goto       Main_loop
            INC_MIN    min_al_2,min10_al_2
            goto       Main_loop

Inc_hour_al
            clrf       IND_seconds    ; Сбрасываем счетчик времени работы индикации
            btfsc      FLAGS,Al_mode  ; Аналогично с часами буд-ков
            goto       $+2
            goto       Inc_hour_al_2

            btfss      FLAGS,Al_on
            goto       Main_loop
            INC_HOUR   hour_al_1,hour10_al_1
            goto       Main_loop
Inc_hour_al_2
            btfss      FLAGS_2,Al_on2
            goto       Main_loop
            INC_HOUR   hour_al_2,hour10_al_2
            goto       Main_loop

 ; ----------- Здесь изменяется коэффициент коррекции времени ---------------

Time_set_inc
            clrf  IND_seconds ; Сбрасываем счетчик времени работы индикации
            incf  TIME_SET,f
            movfw TIME_SET
            xorlw H'10'       ; Коэффициент коррекции времени может принимать
            btfsc STATUS,Z    ; значения от 00h до 0Fh
            clrf  TIME_SET
            goto  Main_loop

Time_set_dec
            clrf  IND_seconds
            decf  TIME_SET,f
            movfw TIME_SET
            xorlw H'FF'
            btfss STATUS,Z
            goto  Main_loop
            movlw H'F'
            movwf TIME_SET
            goto  Main_loop

 ; ************ Дальше идут только подпрограммы ******************

 ; ------------- ПОДПРОГРАММА ПОСЛЕДОВАТЕЛЬНОЙ ЗАГРУЗКИ В РЕГИСТР ---------------
 ; В ячейке "Indicator" должен быть предназначенный на вывод код

Serial_transmitting
         movfw Bit_counter     ; Проверяем, все ли разряды загружены
         xorlw 8               ; Если да - выходим из подпрограммы
         BZ    Finish
         bcf   PORTB,1         ; Сбрасываем линию CLK
         bsf   PORTB,0         ; Устанавливаем линию DATA
         btfss Indicator,0     ; Если загружаемый бит равен 0,
         bcf   PORTB,0         ; сбрасываем линию DATA
         bsf   PORTB,1         ; Подаем тактовый сигнал
         rrf   Indicator,f     ; Готовим на вывод
         incf  Bit_counter,f   ; следующий разряд
         goto  Serial_transmitting
Finish
         clrf  Bit_counter     ; Сбрасываем счетчик битов
         return

 ; --------------- ПОДПРОГРАММА ПРОВЕРКИ БУДИЛЬНИКА # 1 -----------------

Alarm_check_1
            bcf    FLAGS,Alarm  ; Сравниваем по порядку регистры десятков часов,
            movfw  hour10_al_1  ; единиц часов, десятков минут и единиц минут
            xorwf  hour10,w     ; Если хоть один из регистров не совпадает с
            BZ     check_hour_1 ; текущим временем, выходим из подпрограммы
            goto   Exit_1
check_hour_1
            movfw  hour_al_1
            xorwf  hour,w
            BZ     check_min10_1
            goto   Exit_1
check_min10_1
            movfw  min10_al_1
            xorwf  min10,w
            BZ     check_min_1
            goto   Exit_1
check_min_1
            movfw  min_al_1
            xorwf  min,w
            BZ     Match_1
            incf   min_al_1,f   ; Если показания часов стали больше показаний
            movfw  min_al_1     ; буд-ка на 1, значит, только что истекла минута
            xorwf  min,w        ; работы буд-ка
            btfsc  STATUS,Z     ; В этом случае восстанавливаем правильное свечение
            call   LEDs_correct ; светодиодов
            decf   min_al_1,f   ; Обратно уменьшаем минуты буд-ка
            goto   Exit_1
Match_1
            btfsc  FLAGS,Al_on
            bsf    FLAGS,Alarm
Exit_1
            return

 ; --------------- ПОДПРОГРАММА ПРОВЕРКИ БУДИЛЬНИКА # 2 -----------------

Alarm_check_2
            bcf    FLAGS_2,Alarm2  ; Аналогично проверяем второй будильник
            movfw  hour10_al_2
            xorwf  hour10,w
            BZ     check_hour_2
            goto   Exit_2
check_hour_2
            movfw  hour_al_2
            xorwf  hour,w
            BZ     check_min10_2
            goto   Exit_2
check_min10_2
            movfw  min10_al_2
            xorwf  min10,w
            BZ     check_min_2
            goto   Exit_2
check_min_2
            movfw  min_al_2
            xorwf  min,w
            BZ     Match_2
            incf   min_al_2,f
            movfw  min_al_2
            xorwf  min,w
            btfsc  STATUS,Z
            call   LEDs_correct
            decf   min_al_2,f
            goto   Exit_2
Match_2
            btfsc  FLAGS_2,Al_on2
            bsf    FLAGS_2,Alarm2
Exit_2
            return

 ; ----------------- ПОДПРОГРАММА ЗАПИСИ В EEPROM -----------------

Write_to_EEPROM

            bsf    STATUS,RP0  ; Банк 1
            bsf    EECON1,WREN ; Разрешаем запись в EEPROM

            MOVLW  H'55'       ; Фирменный "пароль"
            MOVWF  EECON2
            MOVLW  H'AA'
            MOVWF  EECON2
            bsf    EECON1,WR   ; Команда на запись

            bcf    EECON1,WREN ; Запрещаем запись в EEPROM
            bcf    STATUS,RP0  ; Банк 0
            return

 ; ---------------- ПОДПРОГРАММА ЧТЕНИЯ ИЗ EEPROM ---------------

Read_from_EEPROM

            bsf   STATUS,RP0  ; Банк 1
            bsf   EECON1,RD   ; Команда чтения
            nop
            bcf   STATUS,RP0  ; Банк 0
            return

 ; ------------------ ПОДПРОГРАММА ОЖИДАНИЯ ------------------

WAIT

        bsf     STATUS,RP0  ; Возвращаемся из этой подпрограммы
        btfsc   EECON1,EEIF ; только когда будет закончена запись
        goto    $+2         ; в EEPROM (признак - "1" в флаге EEIF)
        goto    WAIT
        bcf     EECON1,EEIF
        bcf     STATUS,RP0
        return

 ; -------------- ПОДПРОГРАММА УСТАНОВКИ ------------------
 ; -------------- ПРАВИЛЬНОГО СВЕЧЕНИЯ СВЕТОДИОДОВ --------

LEDs_correct

        bsf     PORTB,3      ; Включаем светодиод, если включен
        btfsc   FLAGS,Al_on  ; хотя бы один из буд-ков
        bcf     PORTB,3
        btfsc   FLAGS_2,Al_on2
        bcf     PORTB,3
        bsf     PORTA,4      ; Включаем светодиод, если включен
        btfsc   FLAGS,EH_on  ; сигнал "каждый час"
        bcf     PORTA,4
        return

   END
