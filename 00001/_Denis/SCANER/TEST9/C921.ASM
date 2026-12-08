;++++++++++++    Ports    ++++++++++++++

WW55A   equ     0
WW55B   equ     1
WW55C   equ     2
WW55RUS equ     3

WI53A      equ     16
WI53B      equ     17
WI53C      equ     18
WI53RUS    equ     19

REG1       equ     32
REG2       equ     48

;+++++++++++    Constants     +++++++++++

First                   equ     0       ; Порядковый номер 1 датчика
Strobe                  equ     32      ; Порядковый номер строба
StrobeReal              equ     44      ; Реальный номер строба
RowNumber               equ     50      ; Число рядов на тестовом листке
DeviceNumber            equ     32      ; Число столбцов на тестовом листке
ActiveLevelUp           equ     4       ; 
ActiveLevelDw           equ     2
Shure                   equ     2     ; 5
SetVoltageWait          equ     10    ; 20
ScanWait                equ     13    ; 25


; Проводит инициализацию порта ВВ55А
InitWW55Port macro
             ld      a,80h
             out     (WW55RUS),a
             ld      a,0
             out     (WW55A),a
             out     (WW55B),a
             ld      (PortC),a
             out     (WW55C),a
             endm

; Проводит инициализацию таймера ВИ53
InitWI53Port macro
             ld      a,34h
             out     (WI53RUS),a
             ld      a,0
             out     (WI53A),a
             ld      a,255
             out     (WI53A),a
             endm

; Стартовая инициализация всех устройств
InitPort macro
         InitWW55Port
         InitWI53Port
         endm

; Используется для создания временных задержек
; Цифровой диапозон 1..256
Pause   macro   a1
        ld      b,a1
m00#:
        djnz    m00#
        endm

; Используется для создания временных задержек
; Цифровой диапозон 1..256
PauseA  macro   a1
        ld      a,a1
m01#:
        dec     a
        jr      nz,m01#
        endm

; Используется для создания временных задержек
; Цифровой диапозон 1..65536
PauseW  macro   a1
        ld      bc,a1
m02#:
        dec     bc
        ld      a,b
        or      c
        jr      nz,m02#
        endm

Decode  macro
        and     7
        xor     4
        endm

; Устанавливает напряжение на ПУ с сохранением значений информ. светодиодов
; Используется в SetVoltage
OutVoltage macro
        ld      b,a
        ld      a,(PortC)
        and     a,30h
        or      b
        ld      (PortC),a
        out     (WW55C),a
        endm

; Устанавливает информ. светодиоды с сохранением значения напряжения на ПУ
OutRay  macro
        ld      b,a
        ld      a,(PortC)
        and     a,CFh
        or      b
        ld      (PortC),a
        out     (WW55C),a
        endm

; Устанавливает напряжение на ПУ с сохранением значений информ. светодиодов
; Используется в главной программе
SetVoltage macro
        and     3Fh
        rrca
        rrca
        OutVoltage
        PauseA  SetVoltageWait
        endm

LightOn macro
        ld      a,3
        out     (WW55A),a
        ld      a,10h
        OutRay
        endm

LightOff macro
        ld      a,0
        out     (WW55A),a
        OutRay
        endm

FlashInit macro a1, a2
          ld      hl,a1
          ld      (FlashTemp),hl
          ld      (FlashConst),hl
          ld      a,a2
          ld      (FlashFlag),a
          cpl
          ld      l,a
          ld      a,(PortC)
          and     a,l
          ld      (PortC),a
          out     (WW55C),a
          endm
        
FlashLight macro
           ld      hl,(FlashTemp)
           dec     hl
           ld      (FlashTemp),hl
           ld      a,h
           or      l
           jr      nz,FlashExit#
           ld      hl,(FlashConst)
           ld      (FlashTemp),hl
           ld      a,(FlashFlag)
           ld      b,a
           ld      a,(PortC)
           xor     b
           ld      (PortC),a
           out     (WW55C),a
FlashExit#:
           endm

; Генерация фатальной ошибки
FatalError macro a1
           FlashInit  5000, a1
Fa1#:
           FlashLight
           jr   Fa1#
           endm

; По порядковому номеру устройства в ПУ сообщает его реальный номер
GetDevice macro
          exx
          ld      hl,Map
          ld      e,a
          ld      d,0
          add     hl,de
          ld      a,(hl)
          exx
          endm

CopyOk    macro
          ld      a,3
          call    CopyPair
          endm

CopyError macro
          ld      a,0
          call    CopyPair
          endm

;======================================
StackPtr                   equ     33000   ;  Вершина стека
prHolder                   equ     33101   ;  WORD
DeviceIndex                equ     33103   ;  BYTE
DataScanArrayIndex         equ     33104   ;  WORD
PrivateDataScanArrayIndex  equ     33106   ;  WORD
NumberScanArrayIndex       equ     33108   ;  WORD
PortC                      equ     33110   ;  BYTE  Kопия порта ВВ55С
FlashConst                 equ     33111   ;  WORD
FlashTemp                  equ     33113   ;  WORD
FlashFlag                  equ     33115   ;  BYTE
FreeStrobeVoltage          equ     33116   ;  BYTE
DecidedDataIndex           equ     33117   ;  WORD
PaperScanArray             equ     34000   ;  Результат теста качества бумаги
NumberScanArray            equ     34050   ;  Число сканирований каждого ряда
Statistic                  equ     34100   ;  Статистика для одной точки
PrivateDataScanArray       equ     34150   ;  Временные данные сканирования бумаги
DataScanArray              equ     37150   ;  Необработанные данные сканирования бумаги
DecidedData                equ     60000   ;  Обработанные данные сканирования бумаги

; Главная программа
        org     0
        di
        InitPort
        PauseW  1000
        ld      sp,StackPtr
m111:
        call    WaitForPaperIn
        LightOn
        call    ScanPaper
        call    CheckScanPaperResult
        LightOff
        call    ScanData
        call    DecideData
        call    SendResultOfPaperScan
        call    SendResultNumbers
        call    SendResultOfDecided
        call    WaitForPaperOut
        LightOff
        ld      a,0
        out     (WW55A),a
        jr      m111

; Производит тестирование датчиков в ПУ
; В случае неудачи вызывается фатальная ошибка
TestDevices:
        ld      e,First
Te1:
        ld      a,63
        SetVoltage
        ld      a,e
        GetDevice
        ld      b,4
        push    de
        call    MultiScan
        ld      b,l
        srl     b
        srl     b
        ld      a,b
        pop     de
        cp      a,7
        jr      z,Te3
        FatalError  30h
Te3:
        ld      a,e
        cp      DeviceNumber+1
        jr      z,Te4
        inc     e
        jp      Te1
Te4:
        ret

; Производит полное сканирование датчиков в ПУ на рабочее напряжение
; Результат сохраняется в PaperScanArray
; В случае неудачи вызывается фатальная ошибка
ScanPaper:
        call    ClearPaperScanArray
        call    ExecuteScanPaperFast
        ret

ClearPaperScanArray:
        ld      hl,PaperScanArray
        ld      de,PaperScanArray+1
        ld      bc,DeviceNumber
        ld      (hl),0
        ldir
        ret

; Ожидает подачу листка тестирования
; В режиме ожидания медленно мигает сигнальным светодиодом
WaitForPaperIn:
        call    ScanPaper
        ld      a,Strobe
        call    GetVoltageForDevice
        ld      (FreeStrobeVoltage), a
        FlashInit  3000, 10h
        ld      bc,0
        ld      (prHolder),bc
WaI:
        FlashLight
        call    PrivateWaitForPaperIn
        and     a
        jr      z,WaI
        ret
        
ActivateLevel   equ     5
ActivateShure   equ     150

PrivateWaitForPaperIn:
        ld      a,Strobe
        call    GetVoltageForDevice
        SetVoltage
        ld      b,2
        ld      a,StrobeReal
        call    MultiScan
        srl     l
        ld      a,l
        cp      a,ActivateLevel+1
        jr      nc,$Wa1
        ld      hl,(prHolder)
        inc     hl
        ld      (prHolder),hl
        and     a
        ld      bc,ActivateShure
        sbc     hl,bc
        jr      nz,$Wa2
        ld      a,0
        ld      (prHolder),a
        ld      a,1
        ret
$Wa2:
        ld      a,0
        ret
$Wa1:
        ld      a,0
        ld      (prHolder),a
        ret

; Ожидает выдачу листка тестирования
; В режиме ожидания медленно мигает сигнальным светодиодом
WaitForPaperOut:
        call    ScanPaper
        FlashInit  3000, 10h
        ld      bc,0
        ld      (prHolder),bc
WaO:
        FlashLight
        call    PrivateWaitForPaperOut
        and     a
        jr      z,WaO
        ret
        
DisactivateLevel   equ     6
DisactivateShure   equ     500

PrivateWaitForPaperOut:
        ld      a, (FreeStrobeVoltage)
        SetVoltage
        ld      b,2
        ld      a,StrobeReal
        call    MultiScan
        srl     l
        ld      a,l
        cp      a,DisactivateLevel
        jr      c,$Wa1
        ld      hl,(prHolder)
        inc     hl
        ld      (prHolder),hl
        and     a
        ld      bc,DisactivateShure
        sbc     hl,bc
        jr      nz,$Wa2
        ld      a,0
        ld      (prHolder),a
        ld      a,1
        ret
$Wa2:
        ld      a,0
        ret
$Wa1:
        ld      a,0
        ld      (prHolder),a
        ret

CheckScanPaperResult:
        ld      hl,PaperScanArray
        ld      b,33
Ch1:
        ld      a,(hl)
        cp      0
        jr      z,Ch20
        cp      63
        jr      z,Ch21
        inc     hl
        djnz    Ch1
        ret
Ch20:
        FatalError 10h
Ch21:
        FatalError 20h

; Производит непосредственное сканирование датчиков в ПУ
; на рабочее напряжение методом "половинного деления"
ExecuteScanPaperFast:
        ld      b,6
        ld      d,32
Ex0:
        push    bc
        ld      hl,PaperScanArray
        ld      e,First
Ex1:
        ld      a,(hl)
        SetVoltage
        ld      a,e
        GetDevice
        ld      b,4
        push    de
        push    hl
        call    MultiScan
        ld      b,l
        srl     b
        srl     b
        ld      a,b
        pop     hl
        pop     de
        cp      7
        jr      nz,Ex2
        ld      a,(hl)
        and     a
        jr      z,Ex3
        ld      a,(hl)
        sub     d
        ld      (hl),a
        ld      a,d
        cp      1
        jr      nz,Ex3
        inc     (hl)
        jr      Ex3
Ex2:
        ld      a,(hl)
        add     a,d
        ld      (hl),a
Ex3:
        ld      a,e
        cp      DeviceNumber+1
        jr      z,Ex4
        inc     e
        inc     hl
        jr      Ex1
Ex4:
        srl     d
        pop     bc
        djnz    Ex0
        ret

SendResultOfPaperScan:
        ld      hl,PaperScanArray
        ld      bc,DeviceNumber+1
        call    SendData
        ret

IsStrobe:
        ld      a,Strobe
        call    GetVoltageForDevice
        SetVoltage
        ld      b,4
        ld      a,StrobeReal
        call    MultiScan
        srl     l
        srl     l
        ld      a,l
        cp      a,ActiveLevelDw+1
        jr      nc,Is1
        ld      a,(prHolder)
        inc     a
        ld      (prHolder),a
        cp      a,Shure
        jr      nz,Is2
        ld      a,0
        ld      (prHolder),a
        ld      a,1
        ret
Is2:
        ld      a,0
        ret
Is1:
        ld      a,0
        ld      (prHolder),a
        ret
        
IsBlank:
        ld      a,Strobe
        call    GetVoltageForDevice
        SetVoltage
        ld      b,4
        ld      a,StrobeReal
        call    MultiScan
        srl     l
        srl     l
        ld      a,l
        cp      a,ActiveLevelUp
        jr      c,Is3
        ld      a,(prHolder)
        inc     a
        ld      (prHolder),a
        cp      a,Shure
        jr      nz,Is4
        ld      a,0
        ld      (prHolder),a
        ld      a,1
        ret
Is4:
        ld      a,0
        ret
Is3:
        ld      a,0
        ld      (prHolder),a
        ret

; Одна из главных частей программы
; Выполняет сканирование результатов с тестового листка
ScanData:
        ld      a,0
        ld      (prHolder),a
        ld      hl,DataScanArray
        ld      (DataScanArrayIndex),hl
        ld      hl,NumberScanArray
        ld      (NumberScanArrayIndex),hl
        call    ClearDataScanArray
        call    ClearNumberScanArray
        ld      b,RowNumber
Sc3:
        push    bc
        ld      a,First
        ld      (DeviceIndex),a
        LightOff
Sc1:
        call    IsStrobe
        and     a
        jr      z,Sc1
        LightOn
        ld      hl,PrivateDataScanArray
        ld      (PrivateDataScanArrayIndex),hl
Sc2:
        call    PeformData
     
        ld      hl,(PrivateDataScanArrayIndex)
        ld      de,DeviceNumber
        add     hl,de
        ld      (PrivateDataScanArrayIndex),hl

        ld      hl,(NumberScanArrayIndex)
        inc     (hl)
        
        call    IsBlank
        and     a
        jr      z,Sc2
        call    ReadyNextCycle
        pop     bc
        djnz    Sc3
        ret

ReadyNextCycle:
        ld      hl,(NumberScanArrayIndex)
        ld      l,(hl)
        ld      h,0
        and     a
        ld      b,5
Re1:
        rl      l
        rl      h
        djnz    Re1
        push    hl
        pop     bc
        push    bc
        ld      hl,PrivateDataScanArray
        ld      de,(DataScanArrayIndex)
        ldir
        ld      hl,(DataScanArrayIndex)
        pop     de
        add     hl,de
        ld      (DataScanArrayIndex),hl
        
        ld      hl,(NumberScanArrayIndex)
        inc     hl
        ld      (NumberScanArrayIndex),hl
        
        ret

ClearDataScanArray:
        ld      hl,DataScanArray
        ld      de,DataScanArray+1
        ld      bc,DeviceNumber*RowNumber*2-1
        ld      (hl),255
        ldir
        ret

ClearNumberScanArray:
        ld      hl,NumberScanArray
        ld      de,NumberScanArray+1
        ld      bc,DeviceNumber*RowNumber-1
        ld      (hl),0
        ldir
        ret

; Kарта расположения датчиков в ПУ
; Используется для преобразования порядкового номера датчика в реальный
Map     db      0,1,2,3,4,5,     7,8,9,10,11,12,    16,17,18,19,20
        db      23,24,25,26,27,  31,32,33,34,35,    38,39,40,41,42,  44

; Выполняет один цикл сканирования с тестового листка
PeformData:
        ld      b,DeviceNumber
Pe1:
        push    bc
        ld      a,(DeviceIndex)
        call    GetVoltageForDevice
        SetVoltage
        ld      a,(DeviceIndex)
        GetDevice
        call    GetScan
        push    af
        ld      a,(DeviceIndex)
        call    GetPrivateDataScanArrayIndex
        pop     af
        ld      (hl),a
        ld      a,(DeviceIndex)
        inc     a
        cp      a,DeviceNumber
        jr      nz,Pe2
        ld      a,First
Pe2:
        ld      (DeviceIndex),a
        pop     bc
        djnz    Pe1
        ret

SendResultOfScaning:
        ld      ix,NumberScanArray
        ld      hl,0
        ld      d,0
        ld      b,RowNumber
Sen1:
        ld      e,(ix)
        add     hl,de
        inc     ix
        djnz    Sen1
        
        and     a
        ld      b,5
Sen2:
        rl      l
        rl      h
        djnz    Sen2
        push    hl
        pop     bc
        
        ld      hl,DataScanArray
        call    SendData
        ret

SendResultNumbers:
        ld      hl,NumberScanArray
        ld      bc,RowNumber
        call    SendData
        ret
        
SendResultOfDecided:
        ld      hl,DecidedData
        ld      bc,RowNumber * DeviceNumber
        call    SendData
        ret
        
;       Input:  a = Index of DataScanArray
;       Output: hl = DataScanArray+Index
GetPrivateDataScanArrayIndex:
        ld      l,a
        ld      h,0
        ld      de,(PrivateDataScanArrayIndex)
        add     hl,de
        ret
        
;       Input:  a = Index of NumberScanArray
;       Output: hl = NumberScanArray+Index
GetNumberScanArrayIndex:
        ld      l,a
        ld      h,0
        ld      de,(NumberScanArrayIndex)
        add     hl,de
        ret

DecideData:
;  B = Row
;  C = Colom
        push    ix
        ld      hl, DecidedData
        ld      (DecidedDataIndex), hl
        ld      b, RowNumber-1
De10:
        ld      c, 0
De11:
        push    bc
        call    BuildStatistic
        pop     bc
        ld      ix, Statistic
        ld      a, (ix)
        cp      1
        jr      nc, De2
        ld      a, (ix+1)
        cp      1
        jr      nc, De2
        ld      a, (ix+2)
        cp      1
        jr      nc, De2
        ld      a, (ix+3)
        cp      1
        jr      nc, De2
        ld      a, (ix+4)
        cp      1
        jr      nc, De2
        ld      a, (ix+5)
        cp      4
        jr      nc, De2
        jr      De3
De2:
;+++++++++++++++++++++++++       Decided = On
        ld      a, 1
        push    bc
        call    PutDecided
        pop     bc
        jr      De6
De3:
        ld      a, (ix)
        cp      0
        jr      nz, De4
        ld      a, (ix+1)
        cp      0
        jr      nz, De4
        ld      a, (ix+2)
        cp      0
        jr      nz, De4
        ld      a, (ix+3)
        cp      0
        jr      nz, De4
        ld      a, (ix+4)
        cp      0
        jr      nz, De4
        ld      a, (ix+5)
        cp      3
        jr      nz, De4
;+++++++++++++++++++++++++       Decided = Error
        ld      a, 2
        push    bc
        call    PutDecided
        pop     bc
        jr      De6
De4:
;+++++++++++++++++++++++++       Decided = Off
        ld      a, 0
        push    bc
        call    PutDecided
        pop     bc
De6:
        inc     c
        ld      a,c
        cp      DeviceNumber
        jr      nz, De11
        dec     b
	ld	a,b
	cp	255
        jp      nz, De10
        pop     ix
        ret
        
BuildStatistic:
;       B = Row
;       C = Colom
        push    ix
        push    bc
        ld      hl, Statistic
        ld      de, Statistic+1
        ld      bc, 49
        ld      (hl),0
        ldir
        ld      hl, NumberScanArray
        pop     de
        push    de
        ld      e, d
        ld      d, 0
        add     hl, de
        ld      b,(hl)
        pop     de
        push    bc
        push    de
        call    InitStatistic
        pop     de
        pop     bc
        ld      c, 0
Bu2:
        ld      a,c
        cp      b
        jr      nc, Bu1
        push    bc
        push    de
        call    IncStatistic
        pop     de
        pop     bc
        inc     c
        jr      Bu2
Bu1:
        pop     ix
        ret

InitStatistic:
;       D = Row
;       E = Colom
        push    ix
        ld      ix, NumberScanArray
        ld      hl, 0
        ld      b, d
In1:
        ld      a,b
        or      a
        jr      z, In2
        push    de
        ld      a, (ix)
        inc     ix
        ld      e,a
        ld      d,0
        add     hl, de
        pop     de
        dec     b
        jr      In1
In2:
        push    de
        ex      de, hl
        ld      b, DeviceNumber
; hl = b * de
        call    MultWord
        ld      de, DataScanArray
        add     hl, de
        pop     de
        ld      d, 0
        add     hl, de
        ld      (DataScanArrayIndex), hl
        pop     ix
        ret

IncStatistic:
        ld      hl, (DataScanArrayIndex)
        ld      e, (hl)
        ld      d, 0
        ld      bc, 32
        add     hl, bc
        ld      (DataScanArrayIndex), hl
        ld      hl, Statistic
        add     hl, de
        inc     (hl)
        ret

PutDecided:
;       b = Row
;       c = Colom
        ld      hl, (DecidedDataIndex)
        ld      (hl), a
        inc     hl
        ld      (DecidedDataIndex), hl
        ret
        
;=====================================
;=   Common procedures & functions   =
;=====================================
        
; Input:
;       b = times to scan
;       a = device to scan
; Output:
;       a = average ariphmetic sum of all iterations
MultiScanWithApprox:
        ld      c,b
        call    MultiScan
        ld      e,c
        ld      d,0
        call    DivWithApprox
        ld      a,c
        ret

; Input:
;       b = times to scan
;       a = device to scan
; Output:
;       a = ariphmetic sum of all iterations
MultiScanWithDiv:
        ld      c,b
        call    MultiScan
        ld      e,c
        ld      d,0
        call    DivB
        ld      a,c
        ret

; Input:
;       b = times to scan
;       a = device to scan
; Output:
;       hl = sum of all iterations
MultiScan:
        ld      hl,0
Mu1:
        push    af
        call    GetScan
        ld      e,a
        ld      d,0
        add     hl,de
        pop     af
        djnz    Mu1
        ret

GetScan:
        or      80h
        out     (WW55B),a
        and     7Fh
        out     (WW55B),a
        PauseA  ScanWait           ;Время импульма = Pause 18
        in      a,(REG2)
        and     7
        xor     4
        ret

; Input: bc = number to send
;        hl = source
SendData:
Se01:
        push    bc
        ld      a,(hl)
        push    hl
        call    CopyByte
        pop     hl
        pop     bc
        inc     hl
        dec     bc
        ld      a,b
        or      c
        jr      nz,Se01
        ret

ReadByte:
se2:
        in      a,(REG2)
        and     10h
        jr      nz,se2
        in      a,(REG1)
        ld      c,a
        ld      a,8
        out     (WW55A),a
se3:
        in      a,(REG2)
        and     10h
        jr      z,se3
        ld      a,0
        out     (WW55A),a
        ld      a,c
        ret

; Input: a = byte to send
CopyByte:
        ld      b,4
se1:
        push    af
        push    bc
        and     a,3
        call    CopyPair
        pop     bc
        pop     af
        rrca
        rrca
        djnz    se1
        ld      b,a
        call    ReadByte
        cp      a,b
        jr      z,se4
        push    bc
        LightOn
        PauseW  50000
        LightOff
        CopyError
        pop     bc
        ld      a,b
        jr      CopyByte
se4:
        CopyOk
        ret

; Input: a = bit to send
CopyPair:
        or      8
        out     (WW55A),a
se5:
        in      a,(REG2)
        and     10h
        jr      nz,se5
        
        ld      a,0
        out     (WW55A),a
se6:
        in      a,(REG2)
        and     10h
        jr      z,se6
        ret

DivWithApprox:
        push    de
        call    DivB
        and     a
        pop     de
        rr      d
        rr      e
        jr      nc,Di6
        inc     e
Di6:
        and     a
        sbc     hl,de
        jr      c,Di7
        inc     c
Di7:
        ret

;       (hl) / (de) => c
;        hl = remainder
DivB:
        ld      c,1
        ld      b,7
Di10:     
        ld      a,d
        cp      80h
        jr      nc,Di20
        and     a
        rl      e
        rl      d
        rlc     c
        djnz    Di10
Di20:
        ld      b,c
        ld      c,0
Di50:
        and     a
        sbc     hl,de
        jr      nc,Di30
        add     hl,de
        jr      Di40
Di30:
        ld      a,b
        or      c
        ld      c,a
Di40:
        and     a
        rr      d
        rr      e
        and     a
        rr      b
        jr      nc,Di50
        ret

;       (hl':hl) / (de':de) => bc
;        hl':hl = remainder
DivW:
        exx
        ld      bc,1
        exx
        ld      b,15
Di1     exx
        ld      a,d
        cp      80h
        jr      nc,Di2
        exx
        and     a
        rl      e
        rl      d
        exx
        rl      e
        rl      d
        and     a
        rl      c
        rl      b
        exx
        djnz    Di1
        jr      Di2
Di2     ld      bc,0
Di5     and     a
        sbc     hl,de
        exx
        sbc     hl,de
        exx
        jr      nc,Di3
        add     hl,de
        exx
        adc     hl,de
        exx
        jr      Di4
Di3     exx
        ld      a,c
        exx
        or      c
        ld      c,a
        exx
        ld      a,b
        exx
        or      b
        ld      b,a
Di4     exx
        and     a
        rr      d
        rr      e
        exx
        rr      d
        rr      e
        exx
        and     a
        rr      b
        rr      c
        exx
        jr      nc,Di5
        ret

GetVoltageForDevice:
        ld      e,a
        ld      d,0
        ld      hl,PaperScanArray
        add     hl,de
        ld      a,(hl)
        ret

; hl:hl' = de:de' * b
MultLong:
        ld	hl,0
	exx
	ld	hl,0
	exx
	ld	c,1
MuL1:
	ld	a,b
	and	c
	jr	z,MuL2
	add	hl,de
	exx
	adc	hl,de
	exx
MuL2:
	and	a
	rl	e
	rl	d
	exx
	rl	e
	rl	d
	exx
	rlc	c
	jr	nc,MuL1
	ret	

;  hl = de * b
MultWord:
        ld	hl,0
	ld	c,1
MuW1:
	ld	a,b
	and	c
	jr	z,MuW2
	add	hl,de
MuW2:
	and	a
	rl	e
	rl	d
	rlc	c
	jr	nc,MuW1
	ret

