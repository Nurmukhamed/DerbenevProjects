; Date: 2002-1203
;------- Project 'POWERTIP LCD PG240128A Test' -------
; Status: operational

#define CLOCK	D'4000000'
#define	PIC16F628	1
#define DEBUG	0

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

			TITLE	"PROJECT"
			LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init

; initialize and clear LCD screen
			CALL	LCD_ClearScreenGR
			CALL	LCD_ClearScreenTEXT
			CALL	LCD_DisplayInit
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	T_GetChar
			MOVWF	KeyCode

			MOVLW	'G'
			SUBWF	KeyCode,w
			BTFSC	STATUS,Z
			GOTO	Command_G
			MOVLW	'T'
			SUBWF	KeyCode,w
			BTFSC	STATUS,Z
			GOTO	Command_T
			MOVLW	'A'
			SUBWF	KeyCode,w
			BTFSC	STATUS,Z
			GOTO	Command_A
			MOVLW	'S'
			SUBWF	KeyCode,w
			BTFSC	STATUS,Z
			GOTO	Command_S

			MOVF	KeyCode,w
			CALL	LCD_PutCharInc
;			CALL	LCD_StatusRead
;			CALL	DisplayHexValue
MainCycleC:
			GOTO	MainCycle

Command_G:
		CALL	LCD_ClearScreenGR
			GOTO	MainCycleC
Command_T:
		CALL	LCD_ClearScreenTEXT
			GOTO	MainCycleC
Command_P:
		CALL	LCD_GetCharTEXT	; LCD_ScreenPeekGR
			CALL	T_SendChar
			GOTO	MainCycleC
Command_A:
		CALL	LCD_ScrollDown
			GOTO	MainCycleC
Command_S:
		CALL	LCD_ScrollUp
			GOTO	MainCycleC

;--------------------------------------------------------------------
; Scrolls text VRAM one line down
; top line is cleared
LCD_ScrollDown:
; remember current position
			MOVF	CurrentAddressH,w
			MOVWF	OldAddressH
			MOVF	CurrentAddressL,w
			MOVWF	OldAddressL
; begin fill
; clear lower line (right 'above' the screen) in TEXT VRAM
			MOVLW	HIGH	_ScreenSizeX_Bytes
			MOVWF	ByteCounterH
			MOVLW	LOW	_ScreenSizeX_Bytes
			MOVWF	ByteCounterL

			MOVLW	HIGH	(_TextHomeAddress-_ScreenSizeX_Bytes)
			MOVWF	AddressH
			MOVLW	LOW	(_TextHomeAddress-_ScreenSizeX_Bytes)
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP
LCD_ScrollDown_01c:
			MOVLW	' '
			CALL	ASCIItoLCD
			CALL	LCD_PutDataInc

			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollDown_01c
; end fill
			MOVLW	HIGH	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-2))
			MOVWF	PeekAddressH
			MOVLW	LOW	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-2))
			MOVWF	PeekAddressL

			MOVLW	HIGH	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-1))
			MOVWF	PokeAddressH
			MOVLW	LOW	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-1))
			MOVWF	PokeAddressL

			MOVLW	_ScreenSizeY_Bytes
			MOVWF	LineCounter
LCD_ScrollDown_00s:
			MOVLW	ScrollBuffer
			MOVWF	FSR
; read line data to buffer
			MOVLW	HIGH	_ScreenSizeX_Bytes
			MOVWF	ByteCounterH
			MOVLW	LOW	_ScreenSizeX_Bytes
			MOVWF	ByteCounterL

			MOVF	PeekAddressH,w
			MOVWF	AddressH
			MOVF	PeekAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP

LCD_ScrollDown_00:
			CALL	LCD_GetDataInc
			MOVWF	INDF
			INCF	FSR,F

			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollDown_00
; write data 
			MOVLW	ScrollBuffer
			MOVWF	FSR

			MOVLW	HIGH	_ScreenSizeX_Bytes
			MOVWF	ByteCounterH
			MOVLW	LOW	_ScreenSizeX_Bytes
			MOVWF	ByteCounterL

			MOVF	PokeAddressH,w
			MOVWF	AddressH
			MOVF	PokeAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP
LCD_ScrollDown_01:
			MOVF	INDF,w
			INCF	FSR,f
			CALL	LCD_PutDataInc

			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollDown_01

; dec addresses (to the next upper line)
			MOVLW	LOW	_ScreenSizeX_Bytes
			SUBWF	PeekAddressL,f
			BTFSS	STATUS,C
			DECF	PeekAddressH,f
			MOVLW	HIGH	_ScreenSizeX_Bytes
			SUBWF	PeekAddressH,f

			MOVLW	LOW	_ScreenSizeX_Bytes
			SUBWF	PokeAddressL,f
			BTFSS	STATUS,C
			DECF	PokeAddressH,f
			MOVLW	HIGH	_ScreenSizeX_Bytes
			SUBWF	PokeAddressH,f

			DECF	LineCounter,f
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollDown_00s
; restore position
			MOVF	OldAddressH,w
			MOVWF	AddressH
			MOVF	OldAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer

#if 1
; update pointer address
; calculate AddressH+_ScreenSizeX_Bytes

			MOVLW	LOW	_ScreenSizeX_Bytes
			ADDWF	AddressL,f
			BTFSC	STATUS,C
			INCF	AddressH,f
			MOVLW	HIGH	_ScreenSizeX_Bytes
			ADDWF	AddressH,f
			GOTO	LCD_ScrollDown_02
OverflowDown:
; set position to the last (End)
			MOVLW	HIGH	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-0))
			MOVWF	AddressH
			MOVLW	LOW	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-0))
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer
			GOTO	LCD_ScrollDown_03
LCD_ScrollDown_02:
; compare with last screen addr (_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-0))
			MOVLW	HIGH	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-0))
			SUBWF	AddressH,w		; W:=AddressH-nn
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollDown_02b	;
; check lower bytes
			MOVLW	LOW	(_TextHomeAddress+_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes-0))
			SUBWF	AddressL,w		; W:=AddressL-nn
LCD_ScrollDown_02b:
			BTFSC	STATUS,C
			GOTO	OverflowDown		; 
LCD_ScrollDown_02a:
			CALL	LCD_SetAddressPointer
LCD_ScrollDown_03:
#endif
			RETURN

;--------------------------------------------------------------------
; Scrolls text VRAM one line up
; bottom line is cleared
LCD_ScrollUp:
; remember current position
			MOVF	CurrentAddressH,w
			MOVWF	OldAddressH
			MOVF	CurrentAddressL,w
			MOVWF	OldAddressL

; begin fill
; clear lower line (right 'below' the screen) in TEXT VRAM
			MOVLW	HIGH	_ScreenSizeX_Bytes
			MOVWF	ByteCounterH
			MOVLW	LOW	_ScreenSizeX_Bytes
			MOVWF	ByteCounterL

			MOVLW	HIGH	(_TextHomeAddress+_ScreenSizeX_Bytes*_ScreenSizeY_Bytes)
			MOVWF	AddressH
			MOVLW	LOW	(_TextHomeAddress+_ScreenSizeX_Bytes*_ScreenSizeY_Bytes)
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP
LCD_ScrollUp_01c:
			MOVLW	' '
			CALL	ASCIItoLCD
			CALL	LCD_PutDataInc

			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollUp_01c
; end fill
			MOVLW	HIGH	(_TextHomeAddress+_ScreenSizeX_Bytes)
			MOVWF	PeekAddressH
			MOVLW	LOW	(_TextHomeAddress+_ScreenSizeX_Bytes)
			MOVWF	PeekAddressL

			MOVLW	HIGH	(_TextHomeAddress)
			MOVWF	PokeAddressH
			MOVLW	LOW	(_TextHomeAddress)
			MOVWF	PokeAddressL

			MOVLW	_ScreenSizeY_Bytes
			MOVWF	LineCounter
LCD_ScrollUp_00s:
			MOVLW	ScrollBuffer
			MOVWF	FSR
; read line data to buffer
			MOVLW	HIGH	_ScreenSizeX_Bytes
			MOVWF	ByteCounterH
			MOVLW	LOW	_ScreenSizeX_Bytes
			MOVWF	ByteCounterL

			MOVF	PeekAddressH,w
			MOVWF	AddressH
			MOVF	PeekAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP

LCD_ScrollUp_00:
			CALL	LCD_GetDataInc
			MOVWF	INDF
			INCF	FSR,F

			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollUp_00
; write data 
			MOVLW	ScrollBuffer
			MOVWF	FSR

			MOVLW	HIGH	_ScreenSizeX_Bytes
			MOVWF	ByteCounterH
			MOVLW	LOW	_ScreenSizeX_Bytes
			MOVWF	ByteCounterL

			MOVF	PokeAddressH,w
			MOVWF	AddressH
			MOVF	PokeAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP
LCD_ScrollUp_01:
			MOVF	INDF,w
			INCF	FSR,f
			CALL	LCD_PutDataInc

			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollUp_01

; inc addresses (to the next lower line)
			MOVLW	LOW	_ScreenSizeX_Bytes
			ADDWF	PeekAddressL,f
			BTFSC	STATUS,C
			INCF	PeekAddressH,f
			MOVLW	HIGH	_ScreenSizeX_Bytes
			ADDWF	PeekAddressH,f

			MOVLW	LOW	_ScreenSizeX_Bytes
			ADDWF	PokeAddressL,f
			BTFSC	STATUS,C
			INCF	PokeAddressH,f
			MOVLW	HIGH	_ScreenSizeX_Bytes
			ADDWF	PokeAddressH,f

			DECF	LineCounter,f
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollUp_00s
; restore position
			MOVF	OldAddressH,w
			MOVWF	AddressH
			MOVF	OldAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer

#if 1
; update pointer address
; calculate AddressH-_ScreenSizeX_Bytes

			MOVLW	LOW	_ScreenSizeX_Bytes
			SUBWF	AddressL,f
			BTFSS	STATUS,C
			DECF	AddressH,f
			MOVLW	HIGH	_ScreenSizeX_Bytes
			SUBWF	AddressH,f
			BTFSS	STATUS,C
			GOTO	Underflow	; less than 0x0000
			GOTO	LCD_ScrollUp_02
Underflow:
; set position to the initial (Home)
			CALL	SetTextHomeAddress
			GOTO	LCD_ScrollUp_03
LCD_ScrollUp_02:
; compare with _TextHomeAddress
			MOVLW	HIGH	_TextHomeAddress
			SUBWF	AddressH,w		; W:=AddressH-nn
			BTFSS	STATUS,Z
			GOTO	LCD_ScrollUp_02b
; check lower bytes
			MOVLW	LOW	_TextHomeAddress
			SUBWF	AddressL,w		; W:=AddressL-nn
LCD_ScrollUp_02b:
			BTFSS	STATUS,C
			GOTO	Underflow		; C=0 if (-) AddressL<_TextHomeAddress
LCD_ScrollUp_02a:
			CALL	LCD_SetAddressPointer
LCD_ScrollUp_03:
#endif
			RETURN

;--------------------------------------------------------------------
; Gets a char code from VideoRAM (TEXT Area)
; in: PeekAddressH, PeekAddressL
LCD_GetCharTEXT:
; remember current address pointer
			MOVF	CurrentAddressH,w
			MOVWF	OldAddressH
			MOVF	CurrentAddressL,w
			MOVWF	OldAddressL

			MOVF	PeekAddressH,w
			MOVWF	AddressH
			MOVF	PeekAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointerP

			CALL	LCD_ReadyWait
			MOVLW	0xC5			; data read
			CALL	LCD_SendCommand

			CALL	LCD_ReadyWait
			CALL	LCD_DataRead
			MOVWF	ScreenData

; restore address pointer
			MOVF	OldAddressH,w
			MOVWF	AddressH
			MOVF	OldAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer

			MOVF	ScreenData,w
			RETURN

;--------------------------------------------------------------------
; Gets a byte from VideoRAM in GRAPHICS mode
; in: AddressH, AddressL
LCD_ScreenPeekGR:
; remember current address pointer
			MOVF	CurrentAddressH,w
			MOVWF	OldAddressH
			MOVF	CurrentAddressL,w
			MOVWF	OldAddressL

			CALL	LCD_ReadyWait
			MOVLW	0xE0			; command code
			CALL	LCD_SendCommand
LCD_ScreenPeekGR_01:
			CALL	LCD_StatusRead
			ANDLW	(1<<_STA6)
			BTFSS	STATUS,Z
			GOTO	LCD_ScreenPeekGR_01	; if error
; OK
			CALL	LCD_ReadyWait
			CALL	LCD_DataRead
			MOVWF	ScreenData
; restore address pointer
			MOVF	OldAddressH,w
			MOVWF	AddressH
			MOVF	OldAddressL,w
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer

			MOVF	ScreenData,w
			RETURN

;--------------------------------------------------------------------
LCD_ClearScreenGR:
; clear graphics area size
			MOVLW	HIGH	_HomeAddress
			MOVWF	AddressH
			MOVLW	LOW	_HomeAddress
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer

			MOVLW	HIGH	_VRAM_GR_Size
			MOVWF	ByteCounterH
			MOVLW	LOW	_VRAM_GR_Size
			MOVWF	ByteCounterL
LCD_ClearScreenGR_01:
			MOVLW	0x00
			CALL	LCD_PutDataInc
			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ClearScreenGR_01
; set 
			CALL	SetTextHomeAddress
			RETURN

;--------------------------------------------------------------------
LCD_ClearScreenTEXT:
; clear text area size
			CALL	SetTextHomeAddress

			MOVLW	HIGH	_VRAM_TEXT_Size
			MOVWF	ByteCounterH
			MOVLW	LOW	_VRAM_TEXT_Size
			MOVWF	ByteCounterL
LCD_ClearScreenTEXT_01:
			MOVLW	' '
			CALL	ASCIItoLCD
			CALL	LCD_PutDataInc
			DECF	ByteCounterL,f
			MOVLW	0xFF
			SUBWF	ByteCounterL,w
			BTFSC	STATUS,Z
			DECF	ByteCounterH,f
			MOVF	ByteCounterH,w
			IORWF	ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LCD_ClearScreenTEXT_01
; set 
			CALL	SetTextHomeAddress
			RETURN

;--------------------------------------------------------------------
SetTextHomeAddress:
			MOVLW	HIGH	_TextHomeAddress
			MOVWF	AddressH
			MOVLW	LOW	_TextHomeAddress
			MOVWF	AddressL
			CALL	LCD_SetAddressPointer
			RETURN

;--------------------------------------------------------------------
_HomeAddress		EQU	_ScreenSizeX_Bytes*(_ScreenSizeY_Bytes+2);0x0200
_GraphicsAreaSet	SET	_ScreenSizeX_Bytes
_TextHomeAddress	EQU	0x0000+_ScreenSizeX_Bytes
_TextAreaSet		SET	_GraphicsAreaSet

LCD_DisplayInit:

; send set 'GRAPHICS HOME ADDRESS' command
			CALL	LCD_ReadyWait
			MOVLW	LOW	_HomeAddress
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	HIGH	_HomeAddress
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	0x42			; command code
			CALL	LCD_SendCommand

; send set 'GRAPHICS AREA SET' command
			CALL	LCD_ReadyWait
			MOVLW	LOW	_GraphicsAreaSet
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	HIGH	_GraphicsAreaSet
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	0x43			; command code
			CALL	LCD_SendCommand

; send set 'TEXT HOME ADDRESS' command
			CALL	LCD_ReadyWait
			MOVLW	LOW	_TextHomeAddress
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	HIGH	_TextHomeAddress
			CALL	LCD_SendData
			CALL	LCD_ReadyWait

			MOVLW	0x40			; command code
			CALL	LCD_SendCommand

; send set 'TEXT HOME ADDRESS' command
			CALL	LCD_ReadyWait
			MOVLW	LOW	_TextAreaSet
			CALL	LCD_SendData
			CALL	LCD_ReadyWait
			MOVLW	HIGH	_TextAreaSet
			CALL	LCD_SendData
			CALL	LCD_ReadyWait

			MOVLW	0x41			; command code
			CALL	LCD_SendCommand

; send set 'MODE SET' command
			CALL	LCD_ReadyWait
			MOVLW	0x80+0x02	; AND mode
			CALL	LCD_SendCommand
; send set 'DISPLAY MODE' command
			CALL	LCD_ReadyWait
			MOVLW	0x9F
			CALL	LCD_SendCommand

			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ready
LCD_ReadyCheck:
			CALL	LCD_StatusRead
			ANDLW	(1<<_Ready0)|(1<<_Ready1)
			SUBLW	(1<<_Ready0)|(1<<_Ready1)
			BTFSS	STATUS,Z
			GOTO	LCD_ReadyCheckNR
; ready
			BSF	STATUS,Z
			RETLW	0x00
; not ready
LCD_ReadyCheckNR:
			BCF	STATUS,Z
			RETLW	0x01

;--------------------------------------------------------------------
; out: return if LCD is ready
LCD_ReadyWait:
			CALL	LCD_StatusRead
			ANDLW	(1<<_Ready0)|(1<<_Ready1)
			SUBLW	(1<<_Ready0)|(1<<_Ready1)
			BTFSS	STATUS,Z
			GOTO	LCD_ReadyWait
; ready
			RETURN

;--------------------------------------------------------------------
; in: AddressH, AddressL
; also updates CurrentAddressH, CurrentAddressL
LCD_SetAddressPointer:
			CALL	LCD_ReadyWait
			MOVF	AddressL,w
			MOVWF	CurrentAddressL
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVF	AddressH,w
			MOVWF	CurrentAddressH
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	0x24
			CALL	LCD_SendCommand
			RETURN

;--------------------------------------------------------------------
; in: AddressH, AddressL
LCD_SetAddressPointerP:
			CALL	LCD_ReadyWait
			MOVF	AddressL,w
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVF	AddressH,w
			CALL	LCD_SendData

			CALL	LCD_ReadyWait
			MOVLW	0x24
			CALL	LCD_SendCommand
			RETURN

;--------------------------------------------------------------------
_TextHomeMaxAddress	SET	_TextHomeAddress+_VRAM_TEXT_Size
; Put a character to current position on LCD screen, pointer moved to the next address
; in: W=data
LCD_PutCharInc:
			CALL	ASCIItoLCD
			MOVWF	LCD_Data
#if 1
; Verify address range (should not exceed maximum)
			INCF	CurrentAddressL,f
			BTFSC	STATUS,Z
			INCF	CurrentAddressH,f
; Compare
; Compare higher bytes
			MOVLW	HIGH	(_TextHomeMaxAddress+1)
			SUBWF	CurrentAddressH,w		;
			BTFSS	STATUS,Z
			GOTO	LCD_PutCharInc_01
; Compare lower bytes
			MOVLW	LOW	(_TextHomeMaxAddress+1)
			SUBWF	CurrentAddressL,w		;
LCD_PutCharInc_01:
			BTFSS	STATUS,C		;
			GOTO	LCD_PutCharInc_02
; If CurrentAddress>_TextHomeMaxAddress then we're here
Timeout:
			MOVLW	HIGH	(_TextHomeMaxAddress)
			MOVWF	CurrentAddressH
			MOVLW	LOW	(_TextHomeMaxAddress)
			MOVWF	CurrentAddressL
			RETLW	0x00
LCD_PutCharInc_02:
#endif
			CALL	LCD_ReadyWait
			MOVF	LCD_Data,w
			CALL	LCD_SendData

			GOTO	LCD_PutDataInc_01
;--------------------------------------------------------------------
; in: W=data
LCD_PutDataInc:
			MOVWF	LCD_Data
			CALL	LCD_ReadyWait
			MOVF	LCD_Data,w
			CALL	LCD_SendData
LCD_PutDataInc_01:
			CALL	LCD_ReadyWait
			MOVLW	0xC0			; data write with address increment
			CALL	LCD_SendCommand
			RETURN

;--------------------------------------------------------------------
; out: W=data
LCD_GetDataInc:
			CALL	LCD_ReadyWait
			MOVLW	0xC1			; data read with address increment
			CALL	LCD_SendCommand
			CALL	LCD_ReadyWait
			CALL	LCD_DataRead
			RETURN

;--------------------------------------------------------------------
LCD_StatusRead:
			CALL	DeactivateCE
			CALL	SetCommandMode
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			CALL	ActivateRD
			CALL	ActivateCE
			MOVF	PORTB,w
			MOVWF	Status
			CALL	DeactivateCE
			CALL	DeactivateRD
			CALL	SetDataDirPICtoLCD
			MOVF	Status,w
			RETURN

;--------------------------------------------------------------------
LCD_DataRead:
			CALL	DeactivateCE
			CALL	SetDataMode
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			CALL	ActivateRD
			CALL	ActivateCE
			MOVF	PORTB,w
			MOVWF	Status
			CALL	DeactivateCE
			CALL	DeactivateRD
			CALL	SetDataDirPICtoLCD
			MOVF	Status,w
			RETURN

;--------------------------------------------------------------------
; in: W=command
LCD_SendCommand:
			MOVWF	Command
			CALL	SetDataDirPICtoLCD
			MOVF	Command,w
			MOVWF	PORTB
			CALL	SetCommandMode
			CALL	DeactivateRD
			CALL	ActivateWR
			CALL	ActivateCE
			CALL	DeactivateCE
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			RETURN

;--------------------------------------------------------------------
; in: W=data
LCD_SendData:
			MOVWF	Command
			CALL	SetDataDirPICtoLCD
			MOVF	Command,w
			MOVWF	PORTB
			CALL	SetDataMode
			CALL	DeactivateRD
			CALL	ActivateWR
			CALL	ActivateCE
			CALL	DeactivateCE
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			RETURN

;--------------------------------------------------------------------
ActivateRD:
			BCF	RAMportA,_NotRD
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeactivateRD:
			BSF	RAMportA,_NotRD
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActivateWR:
			BCF	RAMportA,_NotWR
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeactivateWR:
			BSF	RAMportA,_NotWR
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SetCommandMode:
			BSF	RAMportA,_Command
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SetDataMode:
			BCF	RAMportA,_Command
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActivateCE:
			BCF	RAMportA,_NotCE
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeactivateCE:
			BSF	RAMportA,_NotCE
			GOTO	UpdatePortA

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	Number
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	Number1
Number:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
Number1:
			CALL	T_SendChar
LowerBits:
			MOVF	HexValue,w
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			CALL	T_SendChar
LowerBitsL:
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTA
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			CLRWDT
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTA,_TRX
#else
			BTFSS	PORTA,_TRX
#endif
			GOTO	T_RX_Error_

#if PARITY
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	T_RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			RETURN
T_RX_Error_:
			MOVLW	0x00
			RETURN

#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10-.4
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
;			GOTO	$+1

;			GOTO	$+1
;			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 4.000MHz resonator and 9600 bits/sec
; 1 command=1 mks
; Period T=4000000/9600=104.1667 commands
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240-136 commands ; 230-136 here (including CALL)
			MOVLW	.22-.14
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN


; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2

			RETURN

;--------------------------------------------------------------------
DelayN08:
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
Init:
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportA
			CALL	UpdatePortA

			RETURN

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoLCD:
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0		; back to bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirLCDtoPIC:
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_B1
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0		; back to bank 0
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B1
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

;--------------------------------------------------------------------
ASCIItoLCD:
#if 1
			MOVWF	Offset
			ADDLW	-D'32'
			RETURN
#else
			MOVWF	Offset
			MOVLW	LOW TimingTable		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH TimingTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL

; adjust
			ORG	($&0xFF00)+(1<<8)
TimingTable:
			RETLW	0x00
			RETLW	0x01
			RETLW	0x02
			RETLW	0x03
			RETLW	0x04
			RETLW	0x05
			RETLW	0x06
			RETLW	0x07
			RETLW	0x08
			RETLW	0x09
			RETLW	0x0A
			RETLW	0x0B
			RETLW	0x0C
			RETLW	0x0D
			RETLW	0x0E
			RETLW	0x0F

			RETLW	0x10
			RETLW	0x11
			RETLW	0x12
			RETLW	0x13
			RETLW	0x14
			RETLW	0x15
			RETLW	0x16
			RETLW	0x17
			RETLW	0x18
			RETLW	0x19
			RETLW	0x1A
			RETLW	0x1B
			RETLW	0x1C
			RETLW	0x1D
			RETLW	0x1E
			RETLW	0x1F

			RETLW	0x20
			RETLW	0x21
			RETLW	0x22
			RETLW	0x23
			RETLW	0x24
			RETLW	0x25
			RETLW	0x26
			RETLW	0x27
			RETLW	0x28
			RETLW	0x29
			RETLW	0x2A
			RETLW	0x2B
			RETLW	0x2C
			RETLW	0x2D
			RETLW	0x2E
			RETLW	0x2F

			RETLW	0x30
			RETLW	0x31
			RETLW	0x32
			RETLW	0x33
			RETLW	0x34
			RETLW	0x35
			RETLW	0x36
			RETLW	0x37
			RETLW	0x38
			RETLW	0x39
			RETLW	0x3A
			RETLW	0x3B
			RETLW	0x3C
			RETLW	0x3D
			RETLW	0x3E
			RETLW	0x3F

			RETLW	0x20	; 0x40 '@'
			RETLW	0x41
			RETLW	0x42
			RETLW	0x43
			RETLW	0x44
			RETLW	0x45
			RETLW	0x46
			RETLW	0x47
			RETLW	0x48
			RETLW	0x49
			RETLW	0x4A
			RETLW	0x4B
			RETLW	0x4C
			RETLW	0x4D
			RETLW	0x4E
			RETLW	0x4F

			RETLW	0x30	; 0x50 'P'
			RETLW	0x31	; 0x51 'Q'
			RETLW	0x32	; 0x52 'R'
			RETLW	0x53
			RETLW	0x54
			RETLW	0x55
			RETLW	0x56
			RETLW	0x57
			RETLW	0x58
			RETLW	0x59
			RETLW	0x5A
			RETLW	0x5B
			RETLW	0x5C
			RETLW	0x5D
			RETLW	0x5E
			RETLW	0x5F

			RETLW	0x60
			RETLW	0x41	; 0x61 'a'
			RETLW	0x42	; 0x62 'b'
			RETLW	0x43	; 0x63 'c'
			RETLW	0x44	; 0x64 'd'
			RETLW	0x45	; 0x65 'e'
			RETLW	0x46	; 0x66 'f'
			RETLW	0x67
			RETLW	0x68
			RETLW	0x69
			RETLW	0x6A
			RETLW	0x6B
			RETLW	0x6C
			RETLW	0x6D
			RETLW	0x6E
			RETLW	0x6F

			RETLW	0x50	; 0x70 'p'
			RETLW	0x51	; 0x71 'q'
			RETLW	0x52	; 0x72 'r'
			RETLW	0x73
			RETLW	0x74
			RETLW	0x75
			RETLW	0x76
			RETLW	0x77
			RETLW	0x78
			RETLW	0x79
			RETLW	0x7A
			RETLW	0x7B
			RETLW	0x7C
			RETLW	0x7D
			RETLW	0x7E
			RETLW	0x7F

			RETLW	0x80
			RETLW	0x81
			RETLW	0x82
			RETLW	0x83
			RETLW	0x84
			RETLW	0x85
			RETLW	0x86
			RETLW	0x87
			RETLW	0x88
			RETLW	0x89
			RETLW	0x8A
			RETLW	0x8B
			RETLW	0x8C
			RETLW	0x8D
			RETLW	0x8E
			RETLW	0x8F

			RETLW	0x90
			RETLW	0x91
			RETLW	0x92
			RETLW	0x93
			RETLW	0x94
			RETLW	0x95
			RETLW	0x96
			RETLW	0x97
			RETLW	0x98
			RETLW	0x99
			RETLW	0x9A
			RETLW	0x9B
			RETLW	0x9C
			RETLW	0x9D
			RETLW	0x9E
			RETLW	0x9F

			RETLW	0xA0
			RETLW	0xA2
			RETLW	0xA3
			RETLW	0xA4
			RETLW	0xA5
			RETLW	0xA6
			RETLW	0xA7
			RETLW	0xA8
			RETLW	0xA9
			RETLW	0xAA
			RETLW	0xAB
			RETLW	0xAC
			RETLW	0xAD
			RETLW	0xAE
			RETLW	0xAF

			RETLW	0xB0
			RETLW	0xB1
			RETLW	0xB2
			RETLW	0xB3
			RETLW	0xB4
			RETLW	0xB5
			RETLW	0xB6
			RETLW	0xB7
			RETLW	0xB8
			RETLW	0xB9
			RETLW	0xBA
			RETLW	0xBB
			RETLW	0xBC
			RETLW	0xBD
			RETLW	0xBE
			RETLW	0xBF

			RETLW	0xC0
			RETLW	0xC1
			RETLW	0xC2
			RETLW	0xC3
			RETLW	0xC4
			RETLW	0xC5
			RETLW	0xC6
			RETLW	0xC7
			RETLW	0xC8
			RETLW	0xC9
			RETLW	0xCA
			RETLW	0xCB
			RETLW	0xCC
			RETLW	0xCD
			RETLW	0xCE
			RETLW	0xCF

			RETLW	0xD0
			RETLW	0xD1
			RETLW	0xD2
			RETLW	0xD3
			RETLW	0xD4
			RETLW	0xD5
			RETLW	0xD6
			RETLW	0xD7
			RETLW	0xD8
			RETLW	0xD9
			RETLW	0xDA
			RETLW	0xDB
			RETLW	0xDC
			RETLW	0xDD
			RETLW	0xDE
			RETLW	0xDF

			RETLW	0xE0
			RETLW	0xE1
			RETLW	0xE2
			RETLW	0xE3
			RETLW	0xE4
			RETLW	0xE5
			RETLW	0xE6
			RETLW	0xE7
			RETLW	0xE8
			RETLW	0xE9
			RETLW	0xEA
			RETLW	0xEB
			RETLW	0xEC
			RETLW	0xED
			RETLW	0xEE
			RETLW	0xEF

			RETLW	0xF0
			RETLW	0xF1
			RETLW	0xF2
			RETLW	0xF3
			RETLW	0xF4
			RETLW	0xF5
			RETLW	0xF6
			RETLW	0xF7
			RETLW	0xF8
			RETLW	0xF9
			RETLW	0xFA
			RETLW	0xFB
			RETLW	0xFC
			RETLW	0xFD
			RETLW	0xFE
			RETLW	0xFF
#endif
;--------------------------------------------------------------------

			END
