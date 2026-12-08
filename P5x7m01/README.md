# P5x7m01

## Overview
Z80 firmware for a scrolling LED text panel ("LED PANEL Project", Rev. A of 2003-05-01): a 5x7-dot matrix display (`_ScreenUnits` = 6 units of 7x16 pixels, 16 characters-wide units) fed by text sent over a 2400 baud 8N1 serial port from a PC terminal, with Russian/Latin/Kazakh character support and settings stored in a 24LC08/16 I2C EEPROM. The entry source is `current/p5x7m01.asm` (about 5000 lines), assembled with the Table Assembler (`current/1.bat` runs `tasm -80`, `hextobin`). `rev.txt` lists the history (2002-12-29 initial to 2003-04-30 EEPROM configuration). Russian user guide in `manuals/x7/usr_gui.txt`, review notes in `notes.txt`, cost spreadsheets, schematics in `sch/`, Kazakh DOS font driver in `kazdrv/`, backup snapshots in `bak/` (021230a .. 030427a and others).

## Interface
- Target CPU: Z80 (`tasm -80`); program ROM at 0000h..7FFFh, RAM at 8000h..FFFFh, stack top `_Stack` = FFFFh [current/1.bat:tasm] [current/p5x7m01.asm:_RAM] [current/p5x7m01.asm:_Stack]
- Reset at 0000h `JP Start`; maskable interrupt vector at 0038h `JP IntHandle` (currently only saves/restores registers and RETI) [current/p5x7m01.asm:Start] [current/p5x7m01.asm:IntHandle]
- Startup path: `StandardModeOperation` -> `HW_Test` -> `RamTest` -> `PowerOnInit`, then prints `PowerOnMessage` on RS232 [current/p5x7m01.asm:StandardModeOperation] [current/p5x7m01.asm:Begin1]
- Key routines: `RefreshLine` (display refresh), `ConfigureMenu`, `UserMenu`, `RunningModeMenu`, `SetSpeedMenu`, `RS232_PrintString`; EEPROM `ReadByteFromEE`, `WriteByteToEE`, `EE_RunningModeWrite`, `EE_RunningModeRead` [current/p5x7m01.asm:RefreshLine] [current/p5x7m01.asm:ConfigureMenu] [current/p5x7m01.asm:SetSpeedMenu] [current/p5x7m01.asm:RS232_PrintString] [current/p5x7m01.asm:WriteByteToEE]
- I/O map: write-only latches `Reg00`..`Reg0D` (column data per unit), `LED_ControlReg` = 0Fh (row select 0..3, `_DisableSelect` bit 4), `ModeReg` = 1Fh (bits `_SCL_OUT`, `_NotSDA_OUT`, `_DiagnosticsLED`, `_PCLK`, `_TX`); read port `StatusReg` = 00h (bits `_RX`, `_SDA_IN`, `_PDAT`) [current/p5x7m01.asm:LED_ControlReg] [current/p5x7m01.asm:ModeReg] [current/p5x7m01.asm:StatusReg]
- EEPROM layout (`_NV_*`): signature word at 0000h, operating mode 0002h, alignment flag 0003h, speed 0004h, text buffer from 0030h (zero-terminated) [current/p5x7m01.asm:_NV_Signature] [current/p5x7m01.asm:_NV_OperatingMode] [current/p5x7m01.asm:_NV_AlignmentFlag] [current/p5x7m01.asm:_NV_Speed] [current/p5x7m01.asm:_NV_TextBuffer]
- Build options: `EEPROM_TYPE` (08), `KAZAKH` (1), `_ScreenUnits` (supported 1..7) [current/p5x7m01.asm:EEPROM_TYPE] [current/p5x7m01.asm:KAZAKH] [current/p5x7m01.asm:_ScreenUnits]
- Included modules: `dos2k7n2.asm` (DOS to KOI-7 N2 table), `d_key2ru.asm` (key to Russian mapping), `chars.asm` (font), `mikohn.asm` (alternative 7-digit BCD serial mode, disabled by `#if 0`/jump to `StandardModeOperation`), header `MOTO.H` [current/p5x7m01.asm:dos2k7n2.asm] [current/p5x7m01.asm:chars.asm] [current/mikohn.asm:MikohnModeOperation]
- Subfolders: `current/` (sources, `P5X7M01.BIN/.LST/.OBJ`, TASM tools), `bak/` (dated snapshots), `kazdrv/` (Kazakh DOS driver `RKKAZ.COM`), `manuals/`, `msc/`, `sch/`

## Invariants
- Serial timing is for a 4 MHz Z80 clock and 2400 baud (`_NR_TX_Const` = 32h; reload constant 19h for RX) [current/p5x7m01.asm:_NR_TX_Const]
- Panel geometry: `_ScreenSizeY` = 7, `_CharSizeX` = 5, `_CharInterval` = 1, giving `_PanelSizeInChars` characters per line [current/p5x7m01.asm:_PanelSizeInChars]
- Addresses 0003h..0037h of ROM are left as FFh "clean entries" for programming additional areas [current/p5x7m01.asm:Start]
- Interrupt handler must preserve AF, BC, DE, HL [current/p5x7m01.asm:IntHandle]
- Text string length is bounded (user guide: 240 characters); `CharBufferLength` is `_PanelSizeInChars`-based [current/p5x7m01.asm:_CharBufferLength]

## Side Effects
- Drives LED column latches and row select ports in `RefreshLine` [current/p5x7m01.asm:RefreshLine] [current/p5x7m01.asm:LED_ControlReg]
- Transmits RS232 text on `_TX` of `ModeReg` [current/p5x7m01.asm:_TX]
- Bit-bangs I2C (`EE_Start`, `EE_Stop`) to the 24LC EEPROM to save speed/alignment/text [current/p5x7m01.asm:EE_Start] [current/p5x7m01.asm:WriteByteToEE]
- Blinks a diagnostics LED [current/p5x7m01.asm:_DiagnosticsLED]

## Verification
- Run: `# no automated tests` (assemble `current/p5x7m01.asm` with TASM `-80` per `current/1.bat`, then `hextobin`)
