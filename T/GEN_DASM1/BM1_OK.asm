
_mask:

;BatteryMonitor1.c,22 :: 		unsigned short mask(unsigned short num) {
;BatteryMonitor1.c,23 :: 		switch (num) {
	GOTO       L_mask0
;BatteryMonitor1.c,24 :: 		case 0 : return 0x3F;
L_mask2:
	MOVLW      63
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,25 :: 		case 1 : return 0x06;
L_mask3:
	MOVLW      6
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,26 :: 		case 2 : return 0x5B;
L_mask4:
	MOVLW      91
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,27 :: 		case 3 : return 0x4F;
L_mask5:nb
	MOVLW      79
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,28 :: 		case 4 : return 0x66;
L_mask6:
	MOVLW      102
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,29 :: 		case 5 : return 0x6D;
L_mask7:
	MOVLW      109
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,30 :: 		case 6 : return 0x7D;
L_mask8:
	MOVLW      125
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,31 :: 		case 7 : return 0x07;
L_mask9:
	MOVLW      7
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,32 :: 		case 8 : return 0x7F;
L_mask10:
	MOVLW      127
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,33 :: 		case 9 : return 0x6F;
L_mask11:
	MOVLW      111
	MOVWF      R0
	GOTO       L_end_mask
;BatteryMonitor1.c,34 :: 		} //case end
L_mask0:
	MOVF       FARG_mask_num+0, 0
	XORLW      0
	BTFSC      STATUS+0, 2
	GOTO       L_mask2
	MOVF       FARG_mask_num+0, 0
	XORLW      1
	BTFSC      STATUS+0, 2
	GOTO       L_mask3
	MOVF       FARG_mask_num+0, 0
	XORLW      2
	BTFSC      STATUS+0, 2
	GOTO       L_mask4
	MOVF       FARG_mask_num+0, 0
	XORLW      3
	BTFSC      STATUS+0, 2
	GOTO       L_mask5
	MOVF       FARG_mask_num+0, 0
	XORLW      4
	BTFSC      STATUS+0, 2
	GOTO       L_mask6
	MOVF       FARG_mask_num+0, 0
	XORLW      5
	BTFSC      STATUS+0, 2
	GOTO       L_mask7
	MOVF       FARG_mask_num+0, 0
	XORLW      6
	BTFSC      STATUS+0, 2
	GOTO       L_mask8
	MOVF       FARG_mask_num+0, 0
	XORLW      7
	BTFSC      STATUS+0, 2
	GOTO       L_mask9
	MOVF       FARG_mask_num+0, 0
	XORLW      8
	BTFSC      STATUS+0, 2
	GOTO       L_mask10
	MOVF       FARG_mask_num+0, 0
	XORLW      9
	BTFSC      STATUS+0, 2
	GOTO       L_mask11
;BatteryMonitor1.c,35 :: 		}
L_end_mask:
	RETURN
; end of _mask

_Display_Data:

;BatteryMonitor1.c,37 :: 		void Display_Data(){
;BatteryMonitor1.c,38 :: 		for (i = 0; i<=100; i++) {
	CLRF       _i+0
L_Display_Data12:
	MOVF       _i+0, 0
	SUBLW      100
	BTFSS      STATUS+0, 0
	GOTO       L_Display_Data13
;BatteryMonitor1.c,39 :: 		DG1 = 1;          // Select Ones Digit
	BCF        RA3_bit+0, 3
;BatteryMonitor1.c,40 :: 		DG2 = 0;
	BSF        RA2_bit+0, 2
;BatteryMonitor1.c,41 :: 		DG3 = 0;
	BSF        RA0_bit+0, 0
;BatteryMonitor1.c,42 :: 		DG4 = 0;
	BSF        RA1_bit+0, 1
;BatteryMonitor1.c,43 :: 		PORTB = DD1;
	MOVF       _DD1+0, 0
	MOVWF      PORTB+0
;BatteryMonitor1.c,44 :: 		delay_ms(5);
	MOVLW      7
	MOVWF      R12
	MOVLW      125
	MOVWF      R13
L_Display_Data15:
	DECFSZ     R13, 1
	GOTO       L_Display_Data15
	DECFSZ     R12, 1
	GOTO       L_Display_Data15
;BatteryMonitor1.c,45 :: 		DG1 = 0;          // Select Ones Digit
	BSF        RA3_bit+0, 3
;BatteryMonitor1.c,46 :: 		DG2 = 1;
	BCF        RA2_bit+0, 2
;BatteryMonitor1.c,47 :: 		DG3 = 0;
	BSF        RA0_bit+0, 0
;BatteryMonitor1.c,48 :: 		DG4 = 0;
	BSF        RA1_bit+0, 1
;BatteryMonitor1.c,49 :: 		PORTB = DD2;
	MOVF       _DD2+0, 0
	MOVWF      PORTB+0
;BatteryMonitor1.c,50 :: 		DP1 = 1;
	BSF        RB7_bit+0, 7
;BatteryMonitor1.c,51 :: 		delay_ms(5);
	MOVLW      7
	MOVWF      R12
	MOVLW      125
	MOVWF      R13
L_Display_Data16:
	DECFSZ     R13, 1
	GOTO       L_Display_Data16
	DECFSZ     R12, 1
	GOTO       L_Display_Data16
;BatteryMonitor1.c,52 :: 		PORTB = 0;
	CLRF       PORTB+0
;BatteryMonitor1.c,53 :: 		DG1 = 0;          // Select Ones Digit
	BSF        RA3_bit+0, 3
;BatteryMonitor1.c,54 :: 		DG2 = 0;
	BSF        RA2_bit+0, 2
;BatteryMonitor1.c,55 :: 		DG3 = 1;
	BCF        RA0_bit+0, 0
;BatteryMonitor1.c,56 :: 		DG4 = 0;
	BSF        RA1_bit+0, 1
;BatteryMonitor1.c,57 :: 		DP1 = 0;
	BCF        RB7_bit+0, 7
;BatteryMonitor1.c,58 :: 		PORTB = DD3;
	MOVF       _DD3+0, 0
	MOVWF      PORTB+0
;BatteryMonitor1.c,59 :: 		delay_ms(5);
	MOVLW      7
	MOVWF      R12
	MOVLW      125
	MOVWF      R13
L_Display_Data17:
	DECFSZ     R13, 1
	GOTO       L_Display_Data17
	DECFSZ     R12, 1
	GOTO       L_Display_Data17
;BatteryMonitor1.c,60 :: 		PORTB = 0;
	CLRF       PORTB+0
;BatteryMonitor1.c,61 :: 		DG1 = 0;          // Select Ones Digit
	BSF        RA3_bit+0, 3
;BatteryMonitor1.c,62 :: 		DG2 = 0;
	BSF        RA2_bit+0, 2
;BatteryMonitor1.c,63 :: 		DG3 = 0;
	BSF        RA0_bit+0, 0
;BatteryMonitor1.c,64 :: 		DG4 = 1;
	BCF        RA1_bit+0, 1
;BatteryMonitor1.c,65 :: 		PORTB = DD4;
	MOVF       _DD4+0, 0
	MOVWF      PORTB+0
;BatteryMonitor1.c,66 :: 		delay_ms(5);
	MOVLW      7
	MOVWF      R12
	MOVLW      125
	MOVWF      R13
L_Display_Data18:
	DECFSZ     R13, 1
	GOTO       L_Display_Data18
	DECFSZ     R12, 1
	GOTO       L_Display_Data18
;BatteryMonitor1.c,67 :: 		DG4 = 0;
	BSF        RA1_bit+0, 1
;BatteryMonitor1.c,68 :: 		PORTB = 0;
	CLRF       PORTB+0
;BatteryMonitor1.c,38 :: 		for (i = 0; i<=100; i++) {
	INCF       _i+0, 1
;BatteryMonitor1.c,69 :: 		}
	GOTO       L_Display_Data12
L_Display_Data13:
;BatteryMonitor1.c,70 :: 		}
L_end_Display_Data:
	RETURN
; end of _Display_Data

_Get_ADC:

;BatteryMonitor1.c,72 :: 		unsigned Get_ADC(){
;BatteryMonitor1.c,73 :: 		ADCON0.GO_NOT_DONE = 1;     // start conversion
	BSF        ADCON0+0, 1
;BatteryMonitor1.c,74 :: 		while (ADCON0.GO_NOT_DONE); // wait for conversion
L_Get_ADC19:
	BTFSS      ADCON0+0, 1
	GOTO       L_Get_ADC20
	GOTO       L_Get_ADC19
L_Get_ADC20:
;BatteryMonitor1.c,75 :: 		return (ADRESH << 8) + ADRESL; // return value
	MOVF       ADRESH+0, 0
	MOVWF      R1
	CLRF       R0
	MOVF       ADRESL+0, 0
	ADDWF      R0, 1
	MOVLW      0
	ADDWFC     R1, 1
;BatteryMonitor1.c,76 :: 		}
L_end_Get_ADC:
	RETURN
; end of _Get_ADC

_main:

;BatteryMonitor1.c,78 :: 		void main() {
;BatteryMonitor1.c,79 :: 		OSCCON = 0b01110000;
	MOVLW      112
	MOVWF      OSCCON+0
;BatteryMonitor1.c,80 :: 		ANSELA = 0b00010000;  // RA4 analog input
	MOVLW      16
	MOVWF      ANSELA+0
;BatteryMonitor1.c,81 :: 		TRISA  = 0b00110000;  // RA4, RA5 inputs
	MOVLW      48
	MOVWF      TRISA+0
;BatteryMonitor1.c,82 :: 		ANSELB = 0x00;        // PORTB all digital outputs
	CLRF       ANSELB+0
;BatteryMonitor1.c,83 :: 		TRISB  = 0x00;
	CLRF       TRISB+0
;BatteryMonitor1.c,84 :: 		DD1 = mask(0);
	CLRF       FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD1+0
;BatteryMonitor1.c,85 :: 		DD2 = mask(0);
	CLRF       FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD2+0
;BatteryMonitor1.c,86 :: 		DD3 = mask(0);
	CLRF       FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD3+0
;BatteryMonitor1.c,87 :: 		DD4 = mask(0);
	CLRF       FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD4+0
;BatteryMonitor1.c,89 :: 		FVRCON = 0b11000011 ;
	MOVLW      195
	MOVWF      FVRCON+0
;BatteryMonitor1.c,92 :: 		ADCON1.ADNREF  = 0; // Vref- is connected to ground
	BCF        ADCON1+0, 2
;BatteryMonitor1.c,93 :: 		ADCON1.ADPREF0 = 1; // Vref+ is 4.096 V
	BSF        ADCON1+0, 0
;BatteryMonitor1.c,94 :: 		ADCON1.ADPREF1 = 1;
	BSF        ADCON1+0, 1
;BatteryMonitor1.c,95 :: 		ADCON1.ADCS0   = 0; // Use conversion clock, Fosc/2
	BCF        ADCON1+0, 4
;BatteryMonitor1.c,96 :: 		ADCON1.ADCS1   = 0; // Fosc = 500 KHz
	BCF        ADCON1+0, 5
;BatteryMonitor1.c,97 :: 		ADCON1.ADCS2   = 0;
	BCF        ADCON1+0, 6
;BatteryMonitor1.c,98 :: 		ADCON1.ADFM    = 1;  // result is right Justified
	BSF        ADCON1+0, 7
;BatteryMonitor1.c,101 :: 		ADCON0.CHS0 = 0;
	BCF        ADCON0+0, 2
;BatteryMonitor1.c,102 :: 		ADCON0.CHS1 = 0;
	BCF        ADCON0+0, 3
;BatteryMonitor1.c,103 :: 		ADCON0.CHS2 = 1;
	BSF        ADCON0+0, 4
;BatteryMonitor1.c,104 :: 		ADCON0.CHS3 = 0;
	BCF        ADCON0+0, 5
;BatteryMonitor1.c,105 :: 		ADCON0.CHS4 = 0;
	BCF        ADCON0+0, 6
;BatteryMonitor1.c,106 :: 		ADCON0.ADON = 1;  // enable A/D converter
	BSF        ADCON0+0, 0
;BatteryMonitor1.c,108 :: 		Display_Data();   // Display all zeros
	CALL       _Display_Data+0
;BatteryMonitor1.c,111 :: 		do {
L_main21:
;BatteryMonitor1.c,112 :: 		ADC_Value = Get_ADC();
	CALL       _Get_ADC+0
	MOVF       R0, 0
	MOVWF      _ADC_Value+0
	MOVF       R1, 0
	MOVWF      _ADC_Value+1
	CLRF       _ADC_Value+2
	CLRF       _ADC_Value+3
;BatteryMonitor1.c,113 :: 		DisplayVolt = ADC_Value * 167;
	MOVF       _ADC_Value+0, 0
	MOVWF      R0
	MOVF       _ADC_Value+1, 0
	MOVWF      R1
	MOVF       _ADC_Value+2, 0
	MOVWF      R2
	MOVF       _ADC_Value+3, 0
	MOVWF      R3
	MOVLW      167
	MOVWF      R4
	CLRF       R5
	CLRF       R6
	CLRF       R7
	CALL       _Mul_32x32_U+0
	MOVF       R0, 0
	MOVWF      _DisplayVolt+0
	MOVF       R1, 0
	MOVWF      _DisplayVolt+1
	MOVF       R2, 0
	MOVWF      _DisplayVolt+2
	MOVF       R3, 0
	MOVWF      _DisplayVolt+3
;BatteryMonitor1.c,114 :: 		DD1 = DisplayVolt/100000;  // Extract DD1
	MOVLW      160
	MOVWF      R4
	MOVLW      134
	MOVWF      R5
	MOVLW      1
	MOVWF      R6
	MOVLW      0
	MOVWF      R7
	CALL       _Div_32x32_S+0
	MOVF       R0, 0
	MOVWF      _DD1+0
;BatteryMonitor1.c,115 :: 		DD1 = mask(DD1);
	MOVF       R0, 0
	MOVWF      FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD1+0
;BatteryMonitor1.c,116 :: 		DD2 = (DisplayVolt/10000)%10;
	MOVLW      16
	MOVWF      R4
	MOVLW      39
	MOVWF      R5
	CLRF       R6
	CLRF       R7
	MOVF       _DisplayVolt+0, 0
	MOVWF      R0
	MOVF       _DisplayVolt+1, 0
	MOVWF      R1
	MOVF       _DisplayVolt+2, 0
	MOVWF      R2
	MOVF       _DisplayVolt+3, 0
	MOVWF      R3
	CALL       _Div_32x32_S+0
	MOVLW      10
	MOVWF      R4
	CLRF       R5
	CLRF       R6
	CLRF       R7
	CALL       _Div_32x32_S+0
	MOVF       R8, 0
	MOVWF      R0
	MOVF       R9, 0
	MOVWF      R1
	MOVF       R10, 0
	MOVWF      R2
	MOVF       R11, 0
	MOVWF      R3
	MOVF       R0, 0
	MOVWF      _DD2+0
;BatteryMonitor1.c,117 :: 		DD2 = mask(DD2);
	MOVF       R0, 0
	MOVWF      FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD2+0
;BatteryMonitor1.c,118 :: 		DD3 = (DisplayVolt/1000)%10;
	MOVLW      232
	MOVWF      R4
	MOVLW      3
	MOVWF      R5
	CLRF       R6
	CLRF       R7
	MOVF       _DisplayVolt+0, 0
	MOVWF      R0
	MOVF       _DisplayVolt+1, 0
	MOVWF      R1
	MOVF       _DisplayVolt+2, 0
	MOVWF      R2
	MOVF       _DisplayVolt+3, 0
	MOVWF      R3
	CALL       _Div_32x32_S+0
	MOVLW      10
	MOVWF      R4
	CLRF       R5
	CLRF       R6
	CLRF       R7
	CALL       _Div_32x32_S+0
	MOVF       R8, 0
	MOVWF      R0
	MOVF       R9, 0
	MOVWF      R1
	MOVF       R10, 0
	MOVWF      R2
	MOVF       R11, 0
	MOVWF      R3
	MOVF       R0, 0
	MOVWF      _DD3+0
;BatteryMonitor1.c,119 :: 		DD3 = mask(DD3);
	MOVF       R0, 0
	MOVWF      FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD3+0
;BatteryMonitor1.c,120 :: 		DD4 = (DisplayVolt/100)%10;
	MOVLW      100
	MOVWF      R4
	CLRF       R5
	CLRF       R6
	CLRF       R7
	MOVF       _DisplayVolt+0, 0
	MOVWF      R0
	MOVF       _DisplayVolt+1, 0
	MOVWF      R1
	MOVF       _DisplayVolt+2, 0
	MOVWF      R2
	MOVF       _DisplayVolt+3, 0
	MOVWF      R3
	CALL       _Div_32x32_S+0
	MOVLW      10
	MOVWF      R4
	CLRF       R5
	CLRF       R6
	CLRF       R7
	CALL       _Div_32x32_S+0
	MOVF       R8, 0
	MOVWF      R0
	MOVF       R9, 0
	MOVWF      R1
	MOVF       R10, 0
	MOVWF      R2
	MOVF       R11, 0
	MOVWF      R3
	MOVF       R0, 0
	MOVWF      _DD4+0
;BatteryMonitor1.c,121 :: 		DD4 = mask(DD4);
	MOVF       R0, 0
	MOVWF      FARG_mask_num+0
	CALL       _mask+0
	MOVF       R0, 0
	MOVWF      _DD4+0
;BatteryMonitor1.c,122 :: 		Display_Data();
	CALL       _Display_Data+0
;BatteryMonitor1.c,123 :: 		} while(1);
	GOTO       L_main21
;BatteryMonitor1.c,126 :: 		}
L_end_main:
	GOTO       $+0
; end of _main
