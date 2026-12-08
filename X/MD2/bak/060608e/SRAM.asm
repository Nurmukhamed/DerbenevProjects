;--------------------------------------------------------------------
; CY7C109B SRAM Routines
; Date: 2005-0828
;--------------------------------------------------------------------

;--------------------------------------------------------------------
; Used RAM locations:
; SRAM_AddressG         EQU     BASERAM+0x00
; SRAM_AddressH         EQU     BASERAM+0x01
; SRAM_AddressL         EQU     BASERAM+0x02
; SRAM_Data             EQU     BASERAM+0x03

; used file "const.asm"
; Address Value is Out of range
; _SRAM_AddressError

;--------------------------------------------------------------------
SRAM_Init:
; initialize ports
; CS
                BSF     LATC,_NOT_SRAM_CS
                BCF     TRISC,_NOT_SRAM_CS
; WE
                BSF     LATC,_NOT_SRAM_WE
                BCF     TRISC,_NOT_SRAM_WE      ; OUT

; OE
                BSF     LATC,_NOT_SRAM_OE
                BCF     TRISC,_NOT_SRAM_OE      ; OUT
; A00..A07
                CLRF    LATE
                MOVLW   0x00    ; OUT
                MOVWF   TRISE
; A08..A15
                CLRF    LATF
                MOVLW   0x00    ; OUT
                MOVWF   TRISF
; A16
                BCF     LATC,_SRAM_A16
                BCF     TRISC,_SRAM_A16
; D0..D7
                CLRF    LATB
                MOVLW   0xFF    ; IN
                MOVWF   TRISB
; Clear Variables
                CLRF    SRAM_AddressG
                CLRF    SRAM_AddressH
                CLRF    SRAM_AddressL
                RETURN

;--------------------------------------------------------------------
; in: SRAM_AddressG, SRAM_AddressH, SRAM_AddressL
; out: SRAM_Data=w
SRAM_Read:
#if 1
; Address range check
                MOVLW   0xFE    ; mask
                ANDWF   SRAM_AddressG,w
                BZ      SRAM_ReadNE     ; OK, continue
; SRAM Memory Address is out of range
                MOVLW   _SRAM_AddressError
                GOTO    CriticalError
SRAM_ReadNE:
#endif
; initial state
; CS
                BSF     LATC,_NOT_SRAM_CS
                BCF     TRISC,_NOT_SRAM_CS
; WE
                BSF     LATC,_NOT_SRAM_WE
                BCF     TRISC,_NOT_SRAM_WE      ; OUT

; OE
                BSF     LATC,_NOT_SRAM_OE
                BCF     TRISC,_NOT_SRAM_OE      ; OUT
; A00..A07
                MOVLW   0x00    ; OUT
                MOVWF   TRISE
; A08..A15
                MOVLW   0x00    ; OUT
                MOVWF   TRISF
; A16
                BCF     TRISC,_SRAM_A16
; D0..D7
                MOVLW   0xFF    ; IN
                MOVWF   TRISB
; Set Address bits
; A16
                BTFSS   SRAM_AddressG,0
                BCF     LATC,_SRAM_A16
                BTFSC   SRAM_AddressG,0
                BSF     LATC,_SRAM_A16
; A08..A15
                MOVF    SRAM_AddressH,w
                MOVWF   LATF
; A00..A07
                MOVF    SRAM_AddressL,w
                MOVWF   LATE
; Activate CS
                BCF     LATC,_NOT_SRAM_CS
                NOP
; Activate OE
                BCF     LATC,_NOT_SRAM_OE
                NOP
; Read Data
                MOVF    PORTB,w
                MOVWF   SRAM_Data
; Deactivate OE
                BSF     LATC,_NOT_SRAM_OE
                NOP
; Deactivate CS
                BSF     LATC,_NOT_SRAM_CS
; Restore Data
                MOVF    SRAM_Data,w
                RETURN
;--------------------------------------------------------------------
; in: SRAM_AddressG, SRAM_AddressH, SRAM_AddressL
; in: W - Data to write
SRAM_Write:
                MOVWF   SRAM_Data
#if 1
; Address range check
                MOVLW   0xFE    ; mask
                ANDWF   SRAM_AddressG,w
                BZ      SRAM_WriteNE    ; OK, continue
; SRAM Memory Address is out of range
                MOVLW   _SRAM_AddressError
                GOTO    CriticalError
SRAM_WriteNE:
#endif
; initial state
; CS
                BSF     LATC,_NOT_SRAM_CS
                BCF     TRISC,_NOT_SRAM_CS
; WE
                BSF     LATC,_NOT_SRAM_WE
                BCF     TRISC,_NOT_SRAM_WE      ; OUT

; OE
                BSF     LATC,_NOT_SRAM_OE
                BCF     TRISC,_NOT_SRAM_OE      ; OUT
; A00..A07
                MOVLW   0x00    ; OUT
                MOVWF   TRISE
; A08..A15
                MOVLW   0x00    ; OUT
                MOVWF   TRISF
; A16
                BCF     TRISC,_SRAM_A16
; D0..D7
                MOVLW   0x00    ; OUT
                MOVWF   TRISB
; Set Address bits
; A16
                BCF     LATC,_SRAM_A16
                BTFSC   SRAM_AddressG,0
                BSF     LATC,_SRAM_A16
; A08..A15
                MOVF    SRAM_AddressH,w
                MOVWF   LATF
; A00..A07
                MOVF    SRAM_AddressL,w
                MOVWF   LATE
; Activate CS
                BCF     LATC,_NOT_SRAM_CS
                NOP
; Write Data
                MOVF    SRAM_Data,w
                MOVWF   PORTB
; Activate WE
                BCF     LATC,_NOT_SRAM_WE
                NOP
; Deactivate WE
                BSF     LATC,_NOT_SRAM_WE
                NOP
; Deactivate CS
                BSF     LATC,_NOT_SRAM_CS
; D0..D7
                MOVLW   0xFF    ; IN
                MOVWF   TRISB
#if 1
; verification
; Activate CS
                BCF     LATC,_NOT_SRAM_CS
                NOP
; Activate OE
                BCF     LATC,_NOT_SRAM_OE
                NOP
; Read Data
                MOVF    PORTB,w
; Deactivate OE
                BSF     LATC,_NOT_SRAM_OE
                NOP
; Deactivate CS
                BSF     LATC,_NOT_SRAM_CS
; compare
                SUBWF   SRAM_Data,w
                BZ      SRAM_Write01
; verification error
                MOVLW   _SRAM_WriteError
                CALL    CriticalError
SRAM_Write01:
#endif
; Restore Data
                MOVF    SRAM_Data,w
                RETURN

;--------------------------------------------------------------------
IncSRAM_Address:
                INCF    SRAM_AddressL,f
                BNZ     IncSRAM_AddressRet
                INCF    SRAM_AddressH,f
                BNZ     IncSRAM_AddressRet
                INCF    SRAM_AddressG,f
IncSRAM_AddressRet:
                RETURN
