# P24x5x7

## Overview
"LED Panel 24x5x7": firmware for a Z80-based scrolling LED indicator panel (24 characters of 5x7 dots, 120x7 pixels, 20 visible characters) driven through serial commands from a PC terminal at 2400 N 8 1. It supports an alternating two-line mode and a running-line mode (up to 240 characters), with Russian/Latin switching (`usr_gui.txt`, in Russian). The entry source is `Current/panel.asm` (Rev. A 6-Feb-2001, modified 23-Nov-2002), built with TASM (`Current/1.bat`: `tasm -80 -x panel.asm`, then `hextobin`). Support sources: `Current/chars.asm` (font table from the SPECIALIST computer), `dos2k7n2.asm`/`win2k7n2.asm`/`d_key2ru.asm`/`key2ru.asm` (code-page tables), `moto.h`, `TESTZ80.ASM` (hardware test). `Bak/` holds about 50 dated snapshots (001023a to 021028), `RS232/` holds pin-out pictures, `tasm/` the TASM archive, `Z80_msc/` Z80 instruction notes. No schematic file is present (only the photo `232.JPG`).

## Interface
- Target: Zilog Z80 (TASM `-80`); reset `JP Start` at 0x0000, maskable interrupt vector `JP IntHandle` at 0x0038 [Current/panel.asm:Start] [Current/panel.asm:IntHandle]
- Start-up: `Start` -> `HW_Test` -> `RamTest` -> `Begin1` (`PowerOnInit`, `ClearScreen`, welcome message over RS-232) [Current/panel.asm:HW_Test] [Current/panel.asm:Begin1]
- Display modes: `AlternateMode` (alternating strings), `RunningMode` and `RunningModeRealtime` (scrolling), `TestingMode`; menu via `UserMenu`, `UserDialogue`, `SetTimeMode`, `SetSpeedMode` [Current/panel.asm:AlternateMode] [Current/panel.asm:RunningMode] [Current/panel.asm:UserMenu]
- Character path: `ProcessChar`, `BufAlignLeft`, `DOS2Koi7n2`, `Convert_EN2RU`, `GR_PutCharXY`, `VR_PutCharXY`, `RefreshLine` [Current/panel.asm:ProcessChar] [Current/panel.asm:GR_PutCharXY] [Current/panel.asm:RefreshLine]
- Software RS-232: `RS232_SendByte`, `RS232_ReceiveByte`, `RS232_ReceiveByteWE`, `RS232_PrintString`, `RX_LineState` [Current/panel.asm:RS232_SendByte] [Current/panel.asm:RS232_ReceiveByte]
- Memory map: program 0000h..7FFFh, RAM 8000h..FFFFh; `_VideoRAM`=0A000h (size 1116), `_VirtualScreenRAM`=09000h; stack `_Stack`=0FFFFh [Current/panel.asm:_RAM] [Current/panel.asm:_VideoRAM] [Current/panel.asm:_Stack]
- Screen geometry: `_ScreenSizeX`=24*5, `_ScreenSizeY`=8, `_CharSizeX`=5, `_CharSizeY`=7, `_PanelSizeInChars`=20 [Current/panel.asm:_ScreenSizeX] [Current/panel.asm:_PanelSizeInChars]
- I/O ports: write-only latches `Reg00`..`Reg0E` (0x00..0x0E), `ModeReg` (0x0F) with bits `_NotEnableAllRegs`=7, `_TX`=6, `_DiagnosticsLED`=5, `_EnableSelect`=3; read `StatusReg` (0x00) bit `_RX`=0 [Current/panel.asm:ModeReg] [Current/panel.asm:StatusReg]
- User strings: `UserString01`, `UserString02` (24 symbols each), `UserSelectedMode`, `_AlternateMode`=1; `_CharBufferLength`=20; `LanguageMode` (`_English`=0, `_Russian`=0xFF) [Current/panel.asm:UserString01] [Current/panel.asm:LanguageMode]

## Invariants
- Serial timing constants are for a 4 MHz clock at 2400 baud: `LD BC,19h` in the delay (18h..1Ah) and `_NR_TX_Const`=32h [Current/panel.asm:RS232_Delay] [Current/panel.asm:_NR_TX_Const]
- Interrupts are disabled at start (`DI`) and `IntHandle` only saves/restores registers and returns with `RETI` [Current/panel.asm:Start] [Current/panel.asm:IntHandle]
- Addresses 0x0003..0x0036 are filled with 0xFF "clean" entries for additional EPROM programming [Current/panel.asm:Start]
- `_VideoRAM_Size` is hard-coded as 1116 because the assembler cannot evaluate the expression (noted in a comment) [Current/panel.asm:_VideoRAM_Size]
- Display is turned off at power-on by setting `_NotEnableAllRegs` and `_TX` in `RamModeReg` [Current/panel.asm:PowerOnInit]
- Hardware must be connected to the PC COM port with power off (`usr_gui.txt`, user manual) [usr_gui.txt:Соединение COM-портов]

## Side Effects
- Writes the mode register and row latches via `OUT` to ports 0x00..0x0F during display refresh [Current/panel.asm:PowerOnInit] [Current/panel.asm:RefreshLine]
- Bit-bangs serial TX through `ModeReg` bit `_TX`, and reads RX from `StatusReg` bit `_RX` [Current/panel.asm:TX_Out] [Current/panel.asm:RX_LineState]
- Toggles a diagnostics LED via `_DiagnosticsLED` [Current/panel.asm:UpdateDiagLED]
- Writes video RAM and virtual screen RAM [Current/panel.asm:ClearScreen] [Current/panel.asm:ClearVirtualScreen]

## Verification
- Run: `tasm -80 -x Current/panel.asm` then `hextobin panel.obj panel.bin` (see `Current/1.bat`; no automated tests; DOS TASM tools are in `Current/TASM.EXE` and `tasm/tasm301.zip`)
