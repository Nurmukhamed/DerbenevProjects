;**********************************************************************
INIT_LCD
       ;********************************  init LCD ********
       MOVLW   B'00110000'    ; Ά ΰ¥£¨αβΰ W $30
       CALL    WR_COMMAND_LCD

;        MOVLW     .32 ; 5mS
       CALL    Big_delay5

       MOVLW   B'00110000'    ; Ά ΰ¥£¨αβΰ W $30
       CALL    WR_COMMAND_LCD

       MOVLW     .175 ; 100mkS
       CALL    delay

       MOVLW   B'00110000'    ; Ά ΰ¥£¨αβΰ W $30
       CALL    WR_COMMAND_LCD

       ; ¤γ¬ ¥¬ ηβ® ¦ª¨ α΅ΰ®α¨«αο ¨ ­ ε®¤¨βαο Ά 8 ΅¨β­®¬ ΰ¥¦¨¬¥

       CALL    Big_delay5
       MOVLW   B'00111000'    ; Ά ΰ¥£¨αβΰ W $38 2 ‘’ 5*8 ’—…  8’
       CALL    WR_COMMAND_LCD


       CALL    Big_delay5
       MOVLW   B'00001110'    ; Ά ΰ¥£¨αβΰ W $0E LCD - ON , CURSOR - ON "_"
       CALL    WR_COMMAND_LCD


       CALL    Big_delay5
       MOVLW   B'00000110'    ; Ά ΰ¥£¨αβΰ W $06 CURSOR AUTO INC
       CALL    WR_COMMAND_LCD


       CALL    Big_delay5
       MOVLW   B'00000011'    ; Ά ΰ¥£¨αβΰ W $03 CURSOR  START POSITION
       goto    WR_COMMAND_LCD

       ;*****************************   END init LCD ********
       ;RETURN

;**********************************************************************



;**********************************************************************
LCD_READ_BUTE    ; ‚‚„ „ƒ ‘‚‹€, “‘ +1, „ ‚ W
       CALL    Big_delay5
               BCF        LCD_E
               BANK1
               MOVLW   B'11111111'        ; PORTD   ;
               MOVWF   TRISD^80
               BANK0


               BSF        LCD_RW
               BSF        LCD_RS ; DATA
               BSF        LCD_E
               NOP
               NOP
               MOVF    LCD_DAT,W
               MOVWF    TEMP
               BCF        LCD_E
               BCF        LCD_RW

               BANK1
               MOVLW   B'00000000'        ; PORTD   ;
               MOVWF   TRISD^80
               BANK0
               MOVF    TEMP,W
           RETURN
; *********************************************************************
WR_COMMAND_LCD
               ; DATA IN W
               BCF        LCD_RW
               BCF        LCD_E
               BCF        LCD_RS ; COMMAND
               MOVWF    LCD_DAT
               BSF        LCD_E
               NOP
               NOP
               BCF        LCD_E
               BSF        LCD_RS ; DATA
               RETURN
;**********************************************************************
;**********************************************************************
LCD_BUTE    ; ‚›‚„ „ƒ ‘‚‹€, “‘ +1, „ ‚ W
               MOVWF    TEMP
;                CALL    BUSY
               CALL    Big_delay5
               MOVF    TEMP,W
WR_DATA_LCD        ; DATA IN W
               MOVWF    TEMP

               BTFSS    FLAG_MOVE_CURSOR
               GOTO     G3ST
               CALL    LCD_INC_CURSOR
               CALL    Big_delay5
G3ST
               ; €’€ ”‹€ƒ‚ …„€’‚€
               ;BCF            FLAG_EDIT_NUMBER
               ;BCF            FLAG_EDIT_DATAIN
               ; …‘‹ “‘’€‚‹… “†›‰ ”‹€ƒ 
               ; “‘ € …’ …‘’… ’ ‘‚‹ … ‚›‚„

               BTFSS    FLAG_EDIT_NUMBER
               GOTO    G3ST_PRN1 ; NE USTANOWLEN
               ;‚…€ “‘€
               MOVLW    0x46
               XORWF    CURSOR,W
               BTFSS    STATUS,Z
               GOTO    G3ST_PRN2
               GOTO    G3ST_END

G3ST_PRN1
               BTFSS    FLAG_EDIT_DATAIN
               GOTO    G3ST_PRN2 ; NE USTANOWLEN
               ;‚…€ “‘€
               MOVLW    0x42
               XORWF    CURSOR,W
               BTFSC    STATUS,Z
               GOTO    G3ST_END
               MOVLW    0x45
               XORWF    CURSOR,W
               BTFSC    STATUS,Z
               GOTO    G3ST_END
               MOVLW    0x48
               XORWF    CURSOR,W
               BTFSC    STATUS,Z
               GOTO    G3ST_END


G3ST_PRN2
               BCF        LCD_RW
               BCF        LCD_E
               BSF        LCD_RS ; DATA
               MOVF    TEMP,W
               MOVWF    LCD_DAT
               BSF        LCD_E
               NOP
               NOP
               BCF        LCD_E

G3ST_END

               GOTO    SET_CURSOR

;**********************************************************************
LCD_CLR        ; —‘’€ € “‘ € 1 ‡–
;        CALL    BUSY        ; €’€ ‘ …ƒ‘’ “€‚‹…
       CALL    Big_delay5
       CLRF    CURSOR

       MOVLW   B'00000001'    ; Ά ΰ¥£¨αβΰ W $01 CURSOR  START POSITION
       GOTO    WR_COMMAND_LCD

; *********************************************************************
SET_CURSOR    ; “‘’‚’ “‘ ‚ …‘TO N CURSOR

;        CALL    BUSY        ; €’€ ‘ …ƒ‘’ “€‚‹…
       CALL    Big_delay5
       MOVLW   B'10000000'    ; γαβ ­®Ά¨βμ ’ €„›
       IORWF    CURSOR,0
       GOTO    WR_COMMAND_LCD

;**********************************************************************


LCD_DEC_CURSOR
               DECF    CURSOR,1
       MOVLW   0xFF
       XORWF    CURSOR,0
       BTFSC    STATUS,Z
       GOTO     G4ST
       MOVLW   0x3F
       XORWF    CURSOR,0
       BTFSC    STATUS,Z
       GOTO     G5ST
           GOTO    SET_CURSOR

G4ST

       MOVLW   0x4F
       MOVWF    CURSOR
       GOTO    SET_CURSOR


G5ST
       MOVLW   0x0F
       MOVWF    CURSOR
       GOTO    SET_CURSOR

;**********************************************************************
LCD_INC_CURSOR

       INCF    CURSOR,1
       MOVLW   D'16'
       XORWF    CURSOR,0
       BTFSC    STATUS,Z
       GOTO     G2ST
       MOVLW   D'80'
       XORWF    CURSOR,0
       BTFSC    STATUS,Z
       GOTO     G1ST
       GOTO    SET_CURSOR

G2ST        MOVLW   D'64'
       MOVWF    CURSOR
       GOTO    SET_CURSOR

G1ST        MOVLW   D'0'
       MOVWF    CURSOR
       GOTO    SET_CURSOR
;**********************************************************************
TABLE    ; „‹ ‚›‚„€ —‘…‹ ‚ HEX ”€’…
        ADDWF    PCL,1
       RETLW    30H
       RETLW    31H
       RETLW    32H
       RETLW    33H
       RETLW    34H
       RETLW    35H
       RETLW    36H
       RETLW    37H
       RETLW    38H
       RETLW    39H
       RETLW    41H
       RETLW    42H
       RETLW    43H
       RETLW    44H
       RETLW    45H
       RETLW    46H
;************************************
LCD_NUM        ; ‚›‚„ —‘‹€ 0-F   „ ‚ W
       MOVWF    TEMP1
       movlw     HIGH TABLE     ;load high 8-bit;address of Table
       movwf     PCLATH         ;into PCLATH
       MOVF    TEMP1,0
LCD_NUM1
       ANDLW    B'00001111'
       CALL    TABLE
       BSF        FLAG_MOVE_CURSOR
       GOTO    LCD_BUTE

;************************************
LCD_NUM_D    ; ‚›‚„ —‘‹€ 0-FF   „ ‚ W
       MOVWF    TEMP1
       movlw     HIGH TABLE     ;load high 8-bit;address of Table
       movwf     PCLATH         ;into PCLATH
       SWAPF    TEMP1,0
       CALL    LCD_NUM1
       MOVF    TEMP1,0
       GOTO    LCD_NUM1

; *********************************************************************
