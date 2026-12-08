;When adding/subtracting 16 Bit Variables, I always think of them in the following format:

  A = B +/- C

             

Because this code can always be processed using the instructions:

  movf   C + 1, w               ;  Process the High Byte First

  addwf  B + 1, w               ;   -> Can Also be "subwf"

  movwf  A + 1                  ;  Store the Result

  movf   C, w                   ;  Process the Low Byte

  addwf  B, w                   ;   -> Can Also be "subwf"

  movwf  A

  btfsc  STATUS, C              ;  If "subwf", use "btfss"

   incf  A + 1                  ;   Increment the High Byte

                                ;   If "subwf", use "decf"

             

; ADD: Result=A+B
	MOVF	B_H,w		; Process the High Byte
 	ADDWF	A_H,w		;
	MOVWF	ResultH		; Store the Result
	MOVF	B_L,w		; Process the Low Byte
	ADDWF	A_L,w		;
	MOVWF	ResultL
	BTFSC	STATUS,C	;
	INCF	ResultH,f	; Increment the High Byte

; SUB: Result=A-B
	MOVF	B_H,w		; Process the High Byte
 	SUBWF	A_H,w		;
	MOVWF	ResultH		; Store the Result
	MOVF	B_L,w		; Process the Low Byte
	SUBWF	A_L,w		;
	MOVWF	ResultL
	BTFSS	STATUS,C	;
	DECF	ResultH,f	; Decrement the High Byte

