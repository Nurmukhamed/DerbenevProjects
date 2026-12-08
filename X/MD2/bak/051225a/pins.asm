;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_MODEM_CD_LED           EQU     0x0
_MODEM_STATUS_LED       EQU     0x1
_MODEM_A0               EQU     0x2     ; not used here
_RA3                                    EQU     0x3     ; not used here
_RA4                    EQU     0x4     ; not used here
_RA5                    EQU     0x5     ; not used here

_Init_A                 EQU     0x00    ; for out

; PORTB
_SRAM_D0                EQU     0x0
_SRAM_D1                EQU     0x1
_SRAM_D2                EQU     0x2
_SRAM_D3                EQU     0x3
_SRAM_D4                EQU     0x4
_SRAM_D5                EQU     0x5     ; ICSP_PGM
_SRAM_D6                EQU     0x6     ; ICSP_CLK
_SRAM_D7                EQU     0x7     ; ICSP_DAT

_Init_B                 EQU     (1<<_SRAM_D0)|(1<<_SRAM_D1)|(1<<_SRAM_D2)|(1<<_SRAM_D3)|(1<<_SRAM_D4)|(1<<_SRAM_D5)|(1<<_SRAM_D6)|(1<<_SRAM_D7)

; PORTC
_NOT_SRAM_OE            EQU     0x0     ; out
_NOT_SRAM_CS            EQU     0x1     ; out
_NOT_SRAM_WE            EQU     0x2     ; out
_SRAM_A16               EQU     0x3     ; out
_NOT_EXT_BOARD_PRESENSE EQU     0x4     ; in
_DTR1                   EQU     0x5     ; out
_TX1                    EQU     0x6     ; out
_RX1                    EQU     0x7     ; in

_Init_C                 EQU     (1<<_NOT_EXT_BOARD_PRESENSE)|(1<<_RX1)

; PORTD
_IN_RG_A0               EQU     0x0     ; out
_IN_RG_A1               EQU     0x1     ; out
_IN_RG_A2               EQU     0x2     ; out
_IN_RG_EN               EQU     0x3     ; out
_OUT_RG_EN              EQU     0x4     ; out
_NOT_MODEM_RESET        EQU     0x5     ; out
_MODEM_RX_LED           EQU     0x6     ; out
_MODEM_TX_LED           EQU     0x7     ; out 

_Init_D                 EQU     0x00    ; out

#define RELAY0_PORT     LATD
#define RELAY1_PORT     LATD
#define BUTTON0_PORT    LATD
#define BUTTON1_PORT    LATD

; PORTE
; input for REG data /output port for SRAM Addresses 0..7
_SRAM_A0                EQU     0x0     ; out
_SRAM_A1                EQU     0x1     ; out
_SRAM_A2                EQU     0x2     ; out
_SRAM_A3                EQU     0x3     ; out
_SRAM_A4                EQU     0x4     ; out
_SRAM_A5                EQU     0x5     ; out
_SRAM_A6                EQU     0x6     ; out
_SRAM_A7                EQU     0x7     ; out

_Init_E                 EQU     0x00    ; out

; PORTF
_SRAM_A8                EQU     0x0     ; out
_SRAM_A9                EQU     0x1     ; out
_SRAM_A10               EQU     0x2     ; out
_SRAM_A11               EQU     0x3     ; out
_SRAM_A12               EQU     0x4     ; out
_SRAM_A13               EQU     0x5     ; out
_SRAM_A14               EQU     0x6     ; out
_SRAM_A15               EQU     0x7     ; out

_Init_F                 EQU     0x00    ; out

; PORTG
_DTR2                   EQU     0x0     ; out
_TX2                    EQU     0x1     ; out
_RX2                    EQU     0x2     ; in
_NOT_MODEM_CS           EQU     0x3     ; out
_NOT_MODEM_RD           EQU     0x4     ; out

_Init_G                 EQU     (1<<_RX2)
;--------------------------------------------------------------------
