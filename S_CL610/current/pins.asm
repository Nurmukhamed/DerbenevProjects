;------------------------- Pins descriptions ------------------------

; PORTA
_NotUsed0       EQU     0x0
_NotUsed1       EQU     0x1
_NotUsed2       EQU     0x2
_NotUsed3       EQU     0x3
_IR_DET         EQU     0x4

_Init_A         EQU     (1<<_IR_DET)    ; OUT

; PORTB
_SENSOR_IN      EQU     0x0
_RX             EQU     0x1
_TX             EQU     0x2
_STATUS_LED     EQU     0x3
_PB_NotUsed4    EQU     0x4
_PB5            EQU     0x5
_ICSP_CLK       EQU     0x6
_ICSP_DAT       EQU     0x7

_Init_B         EQU     (1<<_PB_NotUsed4)|(1<<_ICSP_CLK)|(1<<_ICSP_DAT)|(1<<_SENSOR_IN)    ; OUT
