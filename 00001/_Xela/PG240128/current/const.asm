;--------------------------------------------------------------------
; T6963C controller Status bits:
_Ready0			EQU	0x0
_Ready1			EQU	0x1
_STA6			EQU	0x6

; POWERTIP PG-240128A
; 240*128 dots
_ScreenSizeX		EQU	D'240'
_ScreenSizeY		EQU	D'128'
_ScreenSizeX_Bytes	SET	_ScreenSizeX/D'8'
_ScreenSizeY_Bytes	SET	_ScreenSizeY/D'8'
_VRAM_GR_Size		SET	_ScreenSizeX_Bytes*_ScreenSizeY
_VRAM_TEXT_Size		SET	_ScreenSizeX_Bytes*_ScreenSizeY_Bytes

