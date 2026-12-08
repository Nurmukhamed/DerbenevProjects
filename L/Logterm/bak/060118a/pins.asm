;------------------------- Pins descriptions ------------------------

; PORTA
_PA0            EQU 0x0 ; not used
_PA1            EQU 0x1 ; not used
_PA2            EQU 0x2 ; not used
_PA3            EQU 0x3 ; not used
_PA4            EQU 0x4 ; not used
_PA5            EQU 0x5 ; not used

_Init_A         EQU 0x00    ; out (not used)
;--------------------------------------------------------------------

; PORTB
_PCF_INT        EQU 0x0
_T_SENSOR0_IO   EQU 0x1
_T_SENSOR1_IO   EQU 0x2
_PCF_SCL        EQU 0x3
_PCF_SDA        EQU 0x4
_StatusLED      EQU 0x5
_ISCP_CLK       EQU 0x6 ; not used
_ICSP_DAT       EQU 0x7 ; not used


_Init_B         EQU (1<<_T_SENSOR0_IO)|(1<<_T_SENSOR1_IO)|(1<<_PCF_INT)

;--------------------------------------------------------------------
; PORTC
_LP_OSC2        EQU 0x0
_LP_OSC1        EQU 0x1
_EE_WP          EQU 0x2
_EE_SCL         EQU 0x3
_EE_SDA         EQU 0x4
_PC5            EQU 0x5 ; not used
_TERM_TX        EQU 0x6 ; Hardware serial port TX pin
_TERM_RX        EQU 0x7 ; Hardware serial port RX pin

_Init_C         EQU (1<<_LP_OSC2)|(1<<_LP_OSC1)|(1<<_TERM_RX)

;--------------------------------------------------------------------

; Temperature sensors
DSPORT0_IN      EQU PORTA
DSPORT0_RAM     EQU RAMportA
DSPORT0_OUT     EQU PORTA

DSPORT1_IN      EQU PORTA
DSPORT1_RAM     EQU RAMportA
DSPORT1_OUT     EQU PORTA

DSTRIS0         EQU TRISA
DSTRIS1         EQU TRISA

DSBIT0          EQU _T_SENSOR0_IO
DSBIT1          EQU _T_SENSOR1_IO
