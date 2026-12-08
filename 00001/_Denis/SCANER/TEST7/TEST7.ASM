WW55A   equ     0
WW55B   equ     1
WW55C   equ     2
WW55RUS equ     3
WI53    equ     16
REG1    equ     32
REG2    equ     48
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
ActiveLevelUp   equ     4
ActiveLevelDw   equ     2
Shure           equ     5
UndivCycle      equ     32
ScanWait        equ     25
SetVoltageWait  equ     5

WaitPause       equ     300

InitPort macro
        ld      a,80h
        out     (WW55RUS),a
        ld      a,0
        out     (WW55A),a
        ld      (PortC),a
        out     (WW55C),a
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
        ld      b,a
        ld      a,(PortC)
        and     a,30h
        or      b
        ld      (PortC),a
        out     (WW55C),a
        PauseA  SetVoltageWait
        endm

LightOn macro
        ld      a,3
        out     (WW55A),a
;        ld      a,(PortC)
;        or      10h
;        ld      (PortC),a
;        out     (WW55C),a
        endm

LightOff macro
        ld      a,0
        out     (WW55A),a
;        ld      a,(PortC)
;        and     EFh
;        ld      (PortC),a
;        out     (WW55C),a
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

CopyOk    macro
          ld      a,3
          call    CopyPair
          endm

CopyError macro
          ld      a,0
          call    CopyPair
          endm


;======================================
StackPtr                equ     40000
PaperScanArray          equ     52000   ;       Результат теста качества бумаги
PrivatePaperScanArray   equ     52050   ;       Результат теста качества бумаги
DataScanArray           equ     52100   ;       Данные сканирования бумаги
NumberScanArray         equ     56100   ;       Данные сканирования бумаги
ResultOfScaning         equ     58100   ;       BUFFER = 2000
prHolder                equ     60100   ;       BYTE
DeviceIndex             equ     60101   ;       BYTE
DataScanArrayIndex      equ     60102   ;       WORD
NumberScanArrayIndex    equ     60104   ;       WORD
PauseSizeConst          equ     60106
PauseSizeTime           equ     60107
PortC                   equ     60108

        org     0
        di
        Pause   255
        ld      sp,StackPtr
        InitPort
        call    WaitForPaper
        LightOn
        call    ScanPaper
        call    SendResultOfPaperScan
        LightOff
        call    ScanData
        call    DecideData
        call    SendResultNumbers
        call    SendResultOfScaning
        LightOff
        ld      a,0
        out     (WW55A),a
m111:   jr      m111

WaitForDevice:
        ld      bc,0
        ld      (PauseSizeTime),bc
        ld      bc,WaitPause
        ld      (PauseSizeConst),bc
        ld      a,(PortC)
        and     CFh
        ld      (PortC),a
        ld      d,0
Wa10:
        call    ReadByteSpecial
        cp      a,'D'
        jr      nz,Wa11
        inc     d
        jr      z,Wa12
        jr      Wa10
Wa11:
        ld      d,0
        jr      Wa10
Wa12:
        ld      a,4
        out     (WW55A),a
        ret

ReadByteSpecial:
rse2:
        call    Switch12
        in      a,(REG2)
        and     10h
        jr      nz,rse2
        in      a,(REG1)
        ld      c,a
        ld      a,8
        out     (WW55A),a
rse3:
        in      a,(REG2)
        and     10h
        jr      z,rse3
        ld      a,0
        out     (WW55A),a
        ld      a,c
        ret

Switch12:
        ld      bc,(PauseSizeTime)
        ld      a,b
        or      c
        jr      z,Sw1
        dec     bc
        ld      (PauseSizeTime),bc
        ret
Sw1:
        ld      a,(PortC)
        xor     30h
        ld      (PortC),a
        out     (WW55C),a
        ld      bc,(PauseSizeConst)
        ld      (PauseSizeTime),bc
        ret

WaitForPaper:
        ld      a,0
        SetVoltage
Wa2:
        ld      a,First
Wa1:
        push    af
        GetDevice
        call    GetScan
        cp      7
        jr      nz,WaExit
        pop     af
        cp      NumberOfDevice+1
        jr      z,Wa2
        inc     a
        jr      Wa1
WaExit:
        pop     af
        ret

ScanPaper:
        call    ClearPaperScanArray
        call    ExecuteScanPaperFast
;        call    ExecuteScanPaperSlow
        ret

ClearPaperScanArray:
        ld      hl,PaperScanArray
        ld      de,PaperScanArray+1
        ld      bc,NumberOfDevice
        ld      (hl),0
        ldir
        ld      hl,PrivatePaperScanArray
        ld      de,PrivatePaperScanArray+1
        ld      bc,NumberOfDevice
        ld      (hl),0
        ldir
        ret

ExecuteScanPaperFast:
        ld      b,7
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
        ld      b,2
        push    de
        push    hl
        call    MultiScan
        ld      b,l
        srl     b
        ld      a,b
        pop     hl
        pop     de
        cp      7
        jr      nz,Ex2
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
        cp      NumberOfDevice+1
        jr      z,Ex4
        inc     e
        inc     hl
        jr      Ex1
Ex4:
        srl     d
        pop     bc
        djnz    Ex0
        ret

ExecuteScanPaperSlow:
        ld      b,63
Ex00:
        push    bc
        ld      hl,PaperScanArray
;        ld      ix,PrivatePaperScanArray
        ld      e,First
Ex10:
;        ld      a,(ix)
;        and     a
;        jr      nz,Ex20
        ld      a,(hl)
        SetVoltage
        ld      a,e
        GetDevice
        ld      b,8
        push    de
        push    hl
        call    MultiScan
        srl     l
        srl     l
        srl     l
        ld      a,l        
        pop     hl
        pop     de
        cp      7
        jr      z,Ex20
;        ld      a,255
;        ld      (ix),a
Ex30:
        inc   (hl)
Ex20:
        ld      a,e
        cp      NumberOfDevice+1
        jr      z,Ex40
        inc     e
        inc     hl
;        inc     ix
        jr      Ex10
Ex40:
        pop     bc
        djnz    Ex00
        ret

SendResultOfPaperScan:
        ld      hl,PaperScanArray
        ld      bc,NumberOfDevice+1
        call    SendData
        ret

ScanData:
        ld      a,0
        ld      (prHolder),a
        ld      hl,DataScanArray
        ld      (DataScanArrayIndex),hl
        ld      hl,NumberScanArray
        ld      (NumberScanArrayIndex),hl
        call    ClearDataScanArray
        call    ClearNumberScanArray
        ld      b,NumberOfRow
Te3:
        push    bc
        ld      a,First
        ld      (DeviceIndex),a
        LightOff
Te1:
        call    IsStrobe
        cp      1
        jr      nz,Te1
        LightOn
Te2:
        call    PeformData
        call    IsBlank
        cp      1
        jr      nz,Te2
        call    ReadyNextCycle
        pop     bc
        djnz    Te3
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

ReadyNextCycle:
        ld      hl,(DataScanArrayIndex)
        ld      de,NumberOfDevice*2
        add     hl,de
        ld      (DataScanArrayIndex),hl
        ld      hl,(NumberScanArrayIndex)
        ld      de,NumberOfDevice
        add     hl,de
        ld      (NumberScanArrayIndex),hl
        ret

ClearDataScanArray:
        ld      hl,DataScanArray
        ld      de,DataScanArray+1
        ld      bc,NumberOfDevice*NumberOfRow*2-1
        ld      (hl),0
        ldir
        ret

ClearNumberScanArray:
        ld      hl,NumberScanArray
        ld      de,NumberScanArray+1
        ld      bc,NumberOfDevice*NumberOfRow-1
        ld      (hl),0
        ldir
        ret

Map     db      0,1,2,3,4,5,     7,8,9,10,11,12,    16,17,18,19,20
        db      23,24,25,26,27,  31,32,33,34,35,    38,39,40,41,42,  44

Paper   db      0,0,60,60,60,60,60,60,60,60,60,60,60,53,23,49,45,40
        db      60,24,24,35,35,40,42,31,28,39,44,61,40,38,29
        
PeformData:
        ld      b,UndivCycle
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
        call    GetDataScanArrayIndex
        ld      e,(hl)
        inc     hl
        ld      d,(hl)
        dec     hl
        pop     af
        push    hl
        ld      l,a
        ld      h,0
        add     hl,de
        ex      de,hl
        pop     hl
        ld      (hl),e
        inc     hl
        ld      (hl),d
        ld      a,(DeviceIndex)
        call    GetNumberScanArrayIndex
        inc     (hl)
        ld      a,(DeviceIndex)
        inc     a
        cp      a,NumberOfDevice
        jr      nz,Pe2
        ld      a,First
Pe2:
        ld      (DeviceIndex),a
        pop     bc
        djnz    Pe1
        ret

DecideData:
        ld      ix,DataScanArray
        ld      iy,NumberScanArray
        ld      hl,ResultOfScaning
        ld      bc,NumberOfRow*NumberOfDevice
De1:
        push    bc
        push    hl
        ld      l,(ix)
        inc     ix
        ld      h,(ix)
        inc     ix
        ld      e,(iy)
        inc     iy
        ld      d,0
        call    DivB               ;   WithApprox
        pop     hl
        ld      (hl),c
        inc     hl
        pop     bc
        dec     bc
        ld      a,b
        or      c
        jr      nz,De1
        ret
        
SendResultOfScaning:
        ld      hl,ResultOfScaning
        ld      bc,NumberOfDevice*NumberOfRow
        call    SendData
        ret

SendResultNumbers:
        ld      hl,NumberScanArray
        ld      bc,NumberOfDevice*NumberOfRow
        call    SendData
        ret
        
;       Input:  a = Index of DataScanArray
;       Output: hl = DataScanArray+Index
GetDataScanArrayIndex:
        ld      l,a
        ld      h,0
        add     hl,hl
        ld      de,(DataScanArrayIndex)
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
;        or      80h
;        out     (WW55B),a
;        and     7Fh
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

