LIST P=18F4431        ;directive to define processor
   #include <P18F4431.INC>    ;processor specific variable definitions
   #include <Pic18_M.INC>    ;MAcro for PSW
   #include <Lcd_Defs.inc>    ;Определения Констант для модуля

; Msg0    db    0,LCD_First_Init,0xC,0x6,0x1,0    ; последовательность инициализации из описания
; - добавил сюда из файла описания текстовых строк

; Три саб проги для обмена с 44780.
; Тот самый "Драйвер", мать его ...
; Пока даже ОЗУ не пользует - только команды обмена/биты.
; В битовом варианте 4 бита - ЗАРАБОТАЛА.

 global        Write_LCD        ; Пишет байт из WREG в LCD.
; Состояние LCD_RS устанавливается перед вызовом.
; При выходе - LCD_Key_Port на ввод.

 global        Read_LCD_BF        ; Чтение Занятости ЛЦД
; ПодПрога опроса флага занятости LCD модуля, при занятости -
; !!!! возврат на уровень выше !!!! (надеюсь что в главный цикл),
; иначе - просто возврат. Естественно ПОРТИТ WREG.

 global        Read_LCD        ; Читает байт из LCD в WREG.
; Состояние LCD_RS устанавливается перед вызовом.
; При выходе - LCD_Key_Port на ввод.

LCD_Drv        code
Write_LCD
; Состояние LCD_RS устанавливается перед вызовом. Пишет байт из WREG в LCD.
; При выходе - ПортД на ввод. Задержки подобрать надо.
   bcf        LCD_RW,0            ; Очищаем _ЗАПИСЬ_
 .if Short_Lcd_Bus == 1 ; Работа с полу байтами - ну напряги блин ...
; пока пробую битовую версию - в ней биты интерфейса LCD могут
; быть по портам разбросаны как угодно.
;    movwf    Lcd_Buf,0            ; Сохраняем записываемый байт
   bcf        LCD_Key_TRIS,7,0    ; даём
   bcf        LCD_Key_TRIS,6,0    ; выходы
   bcf        LCD_Key_TRIS,5,0    ; старшего
   bcf        LCD_Key_TRIS,4,0    ; полубайта
   movb    WREG,7,0,LCD_Key_Lat,7,0
   movb    WREG,6,0,LCD_Key_Lat,6,0
   movb    WREG,5,0,LCD_Key_Lat,5,0
   movb    WREG,4,0,LCD_Key_Lat,4,0
       rcall    Delay    ; Задержка для осознания
   bsf        LCD_E,0                ; Ставим Енаблу
       rcall    Delay    ; Задержка для осознания
   bcf        LCD_E,0                ; Убираем Енаблу
       rcall    Delay    ; Задержка для осознания
   movb    WREG,3,0,LCD_Key_Lat,7,0 ; Младший
   movb    WREG,2,0,LCD_Key_Lat,6,0 ; полу
   movb    WREG,1,0,LCD_Key_Lat,5,0 ; байт
   movb    WREG,0,0,LCD_Key_Lat,4,0 ; на выход
       rcall    Delay    ; Задержка для осознания
   bsf        LCD_E,0                ; Ставим Енаблу
       rcall    Delay    ; Задержка для осознания
   bcf        LCD_E,0                ; Убираем Енаблу
       rcall    Delay    ; Задержка для осознания
   bsf        LCD_Key_TRIS,7,0    ; даём
   bsf        LCD_Key_TRIS,6,0    ; входы
   bsf        LCD_Key_TRIS,5,0    ; старшего
   bsf        LCD_Key_TRIS,4,0    ; полубайта

 .else    ; По старой схеме - 8 битов - красота ...
       rcall    Delay    ; Задержка для осознания
   clrf    LCD_Key_TRIS,0        ; Порт данных - весь на выход.
   movwf    LCD_Key_Lat,0        ; Байт на выход.
       rcall    Delay    ; Задержка для осознания
   bsf        LCD_E,0                ;
; Следующие два НОПа - проверяю влияют ли на глюк с надёжностью запуска ...
; НЕ ВИНОВАТЫ - ПРОВЕРИЛ.
;        rcall    Delay    ; Задержка для осознания; btfss    LCD_RS,0    ; При записи в Рег КОманд ЖДЕМ КНОПКИ
; rcall    Wait_Debug_Key            ; Очистка Дисплея Произошла - запись происходит
 nop
   bcf        LCD_E,0                ;
   setf    LCD_Key_TRIS,0        ; Порт данных - весь на вход.
 .endif

   return

Read_LCD_BF    ; ПодПрога опроса флага занятости LCD модуля, при занятости -
       ; !!!! возврат на уровень выше !!!! (в главный цикл),
       ; иначе - просто возврат.
       ; 8 бит вариант ПОРТИТ WREG.
   bcf        LCD_RS,0                ; Читаем Регистр команд 44780
 .if Short_Lcd_Bus == 1 ; Работа с полу байтами - ну напряги блин ...
; пока пробую битовую версию - в ней биты интерфейса LCD могут
; быть по портам разбросаны как угодно.
; в полубайтовой версии нет смысла читать весь байт
   bsf        LCD_Key_TRIS,7,0
   bsf        LCD_Key_TRIS,6,0
   bsf        LCD_Key_TRIS,5,0
   bsf        LCD_Key_TRIS,4,0
;    setf    LCD_Key_TRIS,0        ; Порт данных - весь на вход.
;        rcall    Delay    ; Задержка для осознания
   bsf        LCD_RW,0            ; 1=Чтение
;        rcall    Delay    ; Задержка для осознания
   bsf        LCD_E,0                ; 1=Разрешение Выхода
;rcall    Wait_Debug_Key        ;
       rcall    Delay    ; Задержка для осознания
   btfsc    LCD_Key_Port,7,0    ; Читаем флаг занятости

 .if Debug_LCD_Busy == 1
   nop ; - в Отладчике Занятость НЕ читается - а отлаживать хочется.
 .else
   pop        ; при занятости - удаляем адрес вызова из стека
 .endif

;    movb    WREG,7,0,LCD_Key_Port,7,0
;    movf    LCD_Key_Port,W,0    ; Читаем
;        rcall    Delay    ; Задержка для осознания
   bcf        LCD_E,0                ;
       rcall    Delay    ; Задержка для осознания
   bsf        LCD_E,0                ; 1=Разрешение Выхода второй
       rcall    Delay    ; Задержка для осознания
   bcf        LCD_E,0                ;
   bcf        LCD_RW,0            ; Убираем флаг Чтения
;    bsf        LCD_RS,0            ; Выбираем Регистр данных 44780
 .else
   rcall    Read_LCD                ; Читаем Адес+BF
   btfsc    WREG,7,0                ; Проверяем установку BF
;    bra        Busy_Clear
 .if Debug_LCD_Busy == 1
   nop ; - в Отладчике Занятость НЕ читается - а отлаживать хочется.
 .else
   pop        ; при занятости - удаляем адрес вызова из стека
 .endif
   ; для возврата НА УРОВЕНЬ ВЫШЕ ( в главный цикл )
; bsf        Debug_LED,0    ; Ставим Светодиод
   return                            ; Возврат - либо в вызывающий
; модуль, либо - в главный цикл.
Busy_Clear
 bcf        Debug_LED,0    ; Чистим Светодиод
 .endif
   return

Read_LCD
; Состояние LCD_RS устанавливается перед вызовом. Читает байт из LCD в WREG.
; При выходе - ПортД на ввод. Задержки подобрать надо.
; rcall    Wait_Debug_Key        ;
; clrf    LCD_Key_Port,0        ;
 .if Short_Lcd_Bus == 1 ; Работа с полу байтами - ну напряги блин ...
; пока пробую битовую версию - в ней биты интерфейса LCD могут
; быть по портам разбросаны как угодно.
; Чтение байта в полубайтовой версии пока не реализовано.
 .else
   setf    LCD_Key_TRIS,0        ; Порт данных - весь на вход.
   bsf        LCD_RW,0            ; 1=Чтение
       rcall    Delay    ; Задержка для осознания
   bsf        LCD_E,0                ; 1=Разрешение Выхода
;rcall    Wait_Debug_Key        ;
       rcall    Delay    ; Задержка для осознания
   movf    LCD_Key_Port,W,0    ; Читаем
       rcall    Delay    ; Задержка для осознания
   bcf        LCD_E,0                ;
       rcall    Delay    ; Задержка для осознания

   bcf        LCD_RW,0            ; Отладочный запрет смену флага Чтения
 .endif
   return
Delay
;        nop                            ; Задержка для
;        nop                            ; осознания
   return
;******************************************************************************
;End of program

       END
