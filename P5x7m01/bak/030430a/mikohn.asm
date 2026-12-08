#if 0
;--------------------------------------------------------------------
; Check in which mode to operate
		LD	HL,_NV_OperatingMode
		CALL	ReadNV_Loc
		OR	A
		JP	Z,StandardModeOperation
		JP	MikohnModeOperation
#else
		JP	StandardModeOperation
#endif
;--------------------------------------------------------------------
MikohnModeOperation:

; Displays 7 decimal digits (BCD format)
; Gets data from serial interface (2400N81)
;
; R: '#'
; W: CR
; R: 0n nn nn nn CR
; W: '#'

; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers

		LD	A,_TestMode
		LD	(UserSelectedMode),A

MStart2b:
	 	CALL	ClearScreen
		LD	A,00h
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

		LD	HL,WaitSerialMessage
		CALL	PrintString
MStart2b1:
		LD	HL,50000		; about 20 sec
		LD	(DisplayTimeout),HL
MStart2:
		CALL	ShowDelay
		JR	Z,MStart2a	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,MStart2a	; if RS232 active
;
		LD	HL,(DisplayTimeout)
		DEC	HL
		LD	(DisplayTimeout),HL
		LD	A,H
		OR	L
		JR	Z,MStart2b
		JP	MStart2
MStart2a:
		CALL	GetRS232_Data
		JP	MStart2b1

;--------------------------------------------------------------------
GetRS232_Data:
; get current char
		CALL	RS232_ReceiveByteW

		LD	A,00h
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A
		CALL	ClearCharBuffer
; clear data buffer

		CALL	TurnDisplayOff
		CALL	DiagLED_On
		LD	A,_Enter
		CALL	RS232_SendByte
		LD	HL,DataToDisplayBCD
		LD	A,_DataToDisplayLength
		LD	(TempCode),A
#if 1
GetRS232_Data01:
		CALL	RS232_ReceiveByteW
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		DEC	A
		LD	(TempCode),A
		JR	NZ,GetRS232_Data01
#else
		LD	A,12h
		LD	(HL),A
		INC	HL
		LD	A,34h
		LD	(HL),A
		INC	HL
		LD	A,56h
		LD	(HL),A
		INC	HL
		LD	A,0AFh
		LD	(HL),A
#endif

; verify received data (4 bytes) - 7 digits max in BCD format
		LD	HL,DataToDisplayBCD
		LD	DE,DataToDisplayStr
		LD	A,_DataToDisplayLength
		LD	(TempCode),A
; convert data to chars
GetRS232_Data02:
		LD	A,(HL)
		RRCA
		RRCA
		RRCA
		RRCA
		AND	0Fh
		CALL	DisplayHexValueM_01
		LD	(DE),A
		INC	DE
		LD	A,(HL)
		AND	0Fh
		CALL	DisplayHexValueM_01
		LD	(DE),A
		INC	DE
		INC	HL
		LD	A,(TempCode)
		DEC	A
		LD	(TempCode),A
		JR	NZ,GetRS232_Data02
		XOR	A
		LD	(DE),A			; zero-terminate result
; replace leading zeroes ('0') with spaces in char string
		LD	HL,DataToDisplayStr
GetRS232_Data03s:
		LD	A,(HL)
		OR	A
		JR	Z,GetRS232_Data03	; finish
		CP	'0'
		JR	NZ,GetRS232_Data03	; first non-zero=stop
; check if it's the last one
		INC	HL
		XOR	A
		OR	(HL)
		DEC	HL
		JR	Z,GetRS232_Data03
; it's not the last one, replace it
		LD	A,' '
		LD	(HL),A
		INC	HL
		JR	GetRS232_Data03s

GetRS232_Data03:
; Replace '0' to 'O'
		LD	HL,DataToDisplayStr
		LD	B,_DataToDisplayStrLength
GetRS232_Data04:
		LD	A,(HL)
		OR	A
		JR	Z,GetRS232_Data06
		CP	'0'
		JR	NZ,GetRS232_Data05
		LD	(HL),'O'
GetRS232_Data05:
		INC	HL
		DEC	B
		JR	NZ,GetRS232_Data04
GetRS232_Data06:
; Display result (data)
		LD	HL,DataToDisplayStr
		CALL	PrintString
		CALL	DiagLED_Off
		RET
;--------------------------------------------------------------------
DisplayHexValueM_01:
		CP	9+1
		JR	NC,DisplayHexValueM_01a
		ADD	A,'0'
		RET
DisplayHexValueM_01a:
		CP	0Fh+1
		JR	NC,DisplayHexValueM_01b
		ADD	A,'A'-0Ah
		RET
DisplayHexValueM_01b:
		LD	A,'x'	; this should never happen
		RET

;--------------------------------------------------------------------
; Get data from PDAT line
; Hardware: Mikohn1 project
GetDigitalData:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JP	NZ,GetDigitalDataErr

		LD	A,(RamModeReg)
		SET	_PCLK,A
		LD	B,A
		RES	_PCLK,A
		LD	C,A
; set PCLK
		LD	A,B
		OUT	(ModeReg),A
; set waiting timeout
		LD	HL,100		; ???
; wait for start condition
; Read PDAT
GetDigitalData01:
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	NZ,GetDigitalData02
; still no start pulse
		DEC	HL
		LD	A,H
		OR	L
		JR	NZ,GetDigitalData01
; timeout occured
		JP	GetDigitalDataErr
GetDigitalData02:
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
		NOP
; set data buffer
		LD	HL,P_DataBuf
		LD	D,_P_DataBufLength
GetDigitalDataC:
		LD	(HL),0		; initialize data
; #0
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	0,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #1
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	1,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #2
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	2,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #3
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	3,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #4
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	4,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #5
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	5,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #6
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	6,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #7
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	7,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
		
GetDigitalDataA01:
		INC	HL
		DEC	D
		JP	NZ,GetDigitalDataC	; get next byte
GetDigitalDataErr:
; error condition
		XOR	A
GetDigitalDataRet:
		POP	BC
		POP	DE
		POP	HL
		RET

