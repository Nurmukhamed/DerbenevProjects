;----------------- Pins descriptions -----------------

; PORTA
_PCF_SCL                EQU     0x0
_PCF_SDA                EQU     0x1
_T_SENSOR_IO_0          EQU     0x2
_T_SENSOR_IO_1          EQU     0x3
_NotSelectButton        EQU     0x4
_NotCorrectionButton    EQU     0x5

_Init_A                 EQU     (1<<_NotSelectButton)|(1<<_NotCorrectionButton)           ; for input

; PORTB
_PCF_INT                EQU     0x0
_RegSelect0             EQU     0x1
_RegSelect1             EQU     0x2
_RegSelect2             EQU     0x3
_RegSelect3             EQU     0x4
_DATA2                  EQU     0x5     ; out
_ICSP_CLK               EQU     0x6     ; ICSP -not used for I/O
_ICSP_DAT               EQU     0x7     ; ICSP -not used for I/O

_Init_B                 EQU     (1<<_PCF_INT)|(1<<_ICSP_CLK)|(1<<_ICSP_DAT)

; PORTC
_DATA0                  EQU     0x0
_DATA1                  EQU     0x1
_PWM_DIM                EQU     0x2
_DATA3                  EQU     0x3
_DATA4                  EQU     0x4
_DATA5                  EQU     0x5
_DATA6                  EQU     0x6
_DATA7                  EQU     0x7

_Init_C                 EQU     0x00    ; out

;--------------------------------------------------------------------
