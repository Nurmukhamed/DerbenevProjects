;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_InputPhaseA_Voltage    EQU     0x0     ; Analog input
_InputPhaseB_Voltage    EQU     0x1	; Analog input
_VREF_MINUS             EQU     0x2     ; Analog input
_VREF_PLUS              EQU     0x3     ; Analog input
_RA4                    EQU     0x4     ; not used here
_InputPhaseC_Voltage    EQU     0x5     ; Analog input

_Init_A                 EQU     (1<<_InputPhaseA_Voltage)|(1<<_InputPhaseB_Voltage)|(1<<_VREF_MINUS)|(1<<_VREF_PLUS)|(1<<_InputPhaseC_Voltage)    ; for in

; PORTB
_CSEL2                  EQU     0x0	; out
_CSEL1                  EQU     0x1	; out
_PCF_INT                EQU     0x2	; in
_EE_SDA                 EQU     0x3	; in/out
_EE_SCL                 EQU     0x4	; out
_LV_ICSP                EQU     0x5     ; ICSP_PGM
_ICSP_CLK               EQU     0x6     ; ICSP_CLK
_ICSP_DAT               EQU     0x7     ; ICSP_DAT

_Init_B                 EQU     (1<<_PCF_INT)|(1<<_EE_SDA)|(1<<_LV_ICSP)|(1<<_ICSP_CLK)|(1<<_ICSP_DAT)	; for in

; PORTC
_STATUS_LED             EQU     0x0     ; out
_PC1		        EQU     0x1     ; not used == out
_SPEAKER                EQU     0x2     ; out
_PCF_SCL                EQU     0x3     ; out
_PCF_SDA		EQU     0x4     ; in/out
_CSEL0                  EQU     0x5     ; out
_TX1                    EQU     0x6     ; out
_RX1                    EQU     0x7     ; in

_Init_C                 EQU     (1<<_PCF_SDA)|(1<<_RX1)

; PORTD
_PD_LED_SEL0            EQU     0x0     ; out
_PD_LED_SEL1            EQU     0x1     ; out
_PD_LED_SEL2            EQU     0x2     ; out
_PD_LED_SEL_EN          EQU     0x3     ; out
_PD_M_RG_EN             EQU     0x4     ; out
_PD_MSEL_EN             EQU     0x5     ; out
_PD_MSEL1               EQU     0x6     ; out
_PD_MSEL0               EQU     0x7     ; out 

_Init_D                 EQU     0x00    ; out

; PORTE
; LED_REG
_PE0                    EQU     0x0     ; out
_PE1                    EQU     0x1     ; out
_PE2                    EQU     0x2     ; out
_PE3                    EQU     0x3     ; out
_PE4                    EQU     0x4     ; out
_PE5                    EQU     0x5     ; out
_PE6                    EQU     0x6     ; out
_PE7                    EQU     0x7     ; out

_Init_E                 EQU     0x00    ; out

; PORTF
; Input data register
_PF0                    EQU     0x0     ; in
_PF1                    EQU     0x1     ; in
_PF2                    EQU     0x2     ; in
_PF3                    EQU     0x3     ; in
_PF4                    EQU     0x4     ; in
_PF5                    EQU     0x5     ; in
_PF6                    EQU     0x6     ; in
_PF7                    EQU     0x7     ; in

_Init_F                 EQU     0xFF    ; in

; PORTG
_LE                     EQU     0x0     ; out
_TX2                    EQU     0x1     ; out
_RX2                    EQU     0x2     ; in
_DC_A1                  EQU     0x3     ; out
_DC_A0                  EQU     0x4     ; out

_Init_G                 EQU     (1<<_RX2)
;--------------------------------------------------------------------
