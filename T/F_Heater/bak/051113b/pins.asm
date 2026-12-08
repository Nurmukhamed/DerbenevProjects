;------------------------- Pins descriptions ------------------------

; PORTA
_AN0                    EQU     0x0     ; thermal sensor
_AN1                    EQU     0x1     ; not used
_Vref_Minus             EQU     0x2
_Vref_Plus              EQU     0x3
_IGNITION_IN            EQU     0x4     ; not used
_BUTTON_IN              EQU     0x5     ; not used

_Init_A                 EQU     (1<<_AN0)|(1<<_AN1)|(1<<_Vref_Minus)|(1<<_Vref_Plus)|(1<<_IGNITION_IN)|(1<<_BUTTON_IN)        ; for input

; PORTB
_LEVEL_SENSOR_IN        EQU     0x0     ; not used
_INT_BUTTON             EQU     0x1     ; not used
_VALVE1_OUT             EQU     0x2     ; in
_VALVE2_OUT             EQU     0x3     ; in
_SPEAKER                EQU     0x4     ; out
_NOT_SEL_A0             EQU     0x5     ; out
_NOT_SEL_A1             EQU     0x6     ; out
_NOT_SEL_A2             EQU     0x7     ; out

_Init_B                 EQU     (1<<_LEVEL_SENSOR_IN)|(1<<_INT_BUTTON)

; PORTC
_NotSegA                EQU     0x0
_NotSegB                EQU     0x1
_NotSegC                EQU     0x2
_NotSegD                EQU     0x3
_NotSegE                EQU     0x4
_NotSegF                EQU     0x5
_NotSegG                EQU     0x6
_NotSegH                EQU     0x7

_Init_C                 EQU     0x00    ; out

