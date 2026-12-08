;----------------- Pins descriptions --------------

;--------------------------------------------------------------------
; GPIO
_TX1            EQU     0x0     ; serial data output
;_AmberLED       EQU     0x1     ; out
_RedLED         EQU     0x1     ; out
_IR_Data        EQU     0x2     ; always in - active low level pulse at least 50mks
_GP4            EQU     0x4

_Init_GPIO              EQU     (1<<_GP4)|(1<<_IR_Data)


