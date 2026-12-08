;------------------------- Pins descriptions ------------------------

; PORTA
_PA0            EQU     0x0
_PA1            EQU     0x1
_PA2            EQU     0x2
_PA3            EQU     0x3
_IR_Det         EQU     0x4

_Init_A         EQU     (1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)|(1<<_IR_Det)     ; for input

; PORTB
_PB0            EQU     0x0
_PB1            EQU     0x1
_PB2            EQU     0x2
_CCP1           EQU     0x3
_PB4            EQU     0x4
_AlarmLED       EQU     0x5
_PB6            EQU     0x6
_PB7            EQU     0x7

_Init_B         EQU     (1<<_PB6)|(1<<_PB7)
