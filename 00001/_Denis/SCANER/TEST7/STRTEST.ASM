WW55A           equ     0
WW55B           equ     1
WW55C           equ     2
WW55RUS         equ     3
WI53            equ     16
REG1            equ     32
REG2            equ     48
StrReset        equ     64

cmSendError     equ FFh
cmSendData      equ FEh
cmTerminate     equ FDh

;+++++++++++    Constants     +++++++++++

First           equ     0
Strobe          equ     32
StrobeReal      equ     44
NumberOfRow     equ     50
NumberOfDevice  equ     32
ActiveLevelUp   equ     6
ActiveLevelDw   equ     5
Shure           equ     3
UndivCycle      equ     8
ScanWait        equ     16
SetVoltageWait  equ     2
InitPort macro
        ld      a,80h
        out     (WW55RUS),a
        endm

Pause   macro   a1
        ld      b,a1
m00#:
        djnz    m00#
        endm

PauseA  macro   a1
        ld      a,a1
m01#:
        dec     a
        jr      nz,m01#
        endm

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

SetVoltage macro
        and     3Fh
        rrca
        rrca
        out     (WW55C),a
        endm

LightOn macro
        ld      a,3
        out     (WW55A),a
        endm

LightOff macro
        ld      a,0
        out     (WW55A),a
        endm

GetDevice macro
        exx
        ld      hl,Map
        ld      e,a
        ld      d,0
        add     hl,de
        ld      a,(hl)
        exx
        endm

BusyReset macro
          out     (StrReset),a
          endm

MemTest macro   a1,a2
        ld      bc,a2
        ld      hl,8000h
MM1#:
        ld      a,a1
        ld      (hl),a
        cp      (hl)
        jr      z,MM2#
        push    bc
        LightOn
        PauseW  65000
        LightOff
        PauseW  65000
        pop     bc
MM2#:
        inc     hl
        dec     bc
        ld      a,b
        or      c
        jr      nz,MM1#
        endm

;======================================
StackPtr                equ     40000
PaperScanArray          equ     52000   ;       Результат теста качества бумаги
DataScanArray           equ     52050   ;       Данные сканирования бумаги
NumberScanArray         equ     56050   ;       Данные сканирования бумаги
ResultOfScaning         equ     58050   ;       BUFFER = 2000
prHolder                equ     60050   ;       BYTE
DeviceIndex             equ     60051   ;       BYTE
DataScanArrayIndex      equ     60052   ;       WORD
NumberScanArrayIndex    equ     60054   ;       WORD

        org     0
        di
        ld      sp,StackPtr
        Pause   255
        InitPort
        LightOff
 m1:
        in      a,(REG2)
        and     40h
        jr      nz,m1
        LightOn
        PauseW  65000
        BusyReset
        LightOff
        jr      m1
