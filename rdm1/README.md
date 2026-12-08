# rdm1

## Overview
"Memory reader" (RDM, v.22-Mar-1999) firmware for an Intel 8051 with a serial link: a menu over UART lets a PC dump up to 32 KB of external memory (read through hardware-decoded external registers) in four selectable banks. Entry source is `rdm.asm` (MetaLink ASM51, built by `1.bat` with `ASM51.EXE` and `HEXTOBIN.EXE`); outputs `rdm.HEX`, `rdm.BIN`, `rdm.LST`, `RESULTS.TXT` (0 errors). `schema/` has two schematic JPGs; `autobaud/` holds a stand-alone autobaud-detect asm sample; `res/` and `rom/` hold captured dump logs (`00`..`05`), a C comparison utility `res/main.c` and sample binaries of various sizes.

## Interface
- Assembler directive `$MOD51` (8051 family) [rdm.asm:MOD51]
- Reset: `JMP Start` at 0000h; all other vectors (0003h, 000Bh, 0013h, 001Bh, 0023h) are `RETI` [rdm.asm:Start]
- Serial protocol (9600 8N1, `baud_const EQU 247`): menu keys '0'..'3' dump bank 0..3, 's' toggles silent mode (suppress menu) [rdm.asm:baud_const] [rdm.asm:SelKey0] [rdm.asm:SelKey4] [rdm.asm:BR04]
- Dump output: `RamSize EQU 32768` bytes sent raw via `SendDataToPC`; menu text from `MainMenuText` [rdm.asm:RamSize] [rdm.asm:SendDataToPC] [rdm.asm:MainMenuText]
- Memory-mapped external registers: `LowAddrPort` (0000h, output), `HighAddrPort` (0x2000, output), `DataPort` (0x4000, input) [rdm.asm:LowAddrPort] [rdm.asm:HighAddrPort] [rdm.asm:DataPort]
- RAM variables: `Flag` 28h (`_Silent` bit 0), `RamCounterH` 29h, `RamCounterL` 2Ah [rdm.asm:Flag] [rdm.asm:RamCounterH]
- Routines: `GetChar`, `PutChar`, `PutString`, `PowerOnInit`, `Selection`, `UpdateAddrPorts`, `GetRamData` [rdm.asm:GetChar] [rdm.asm:PowerOnInit]
- `autobaud/AUTOBAUD.ASM` — `.equ baud_const, 0` selects automatic baud detection [autobaud/AUTOBAUD.ASM:baud_const]

## Invariants
- Baud formula `baud_const = 256 - (crystal / (12 * 16 * baud))`; 247 corresponds to 9600 baud with SMOD double-baud set and ~16 MHz crystal [rdm.asm:baud_const] [rdm.asm:PowerOnInit]
- Stack pointer initialised to 30h, register bank 0 selected [rdm.asm:PowerOnInit]
- `ti` is kept set during normal operation and `ri` cleared; `PutChar` spins on `ti`, `GetChar` on `ri` [rdm.asm:PutChar] [rdm.asm:GetChar]
- Dump length ends when `RamCounterH` reaches `HIGH RamSize` [rdm.asm:SendDataToPC]
- `SelectMemoryBank` is an empty stub (`RET`), so bank selection has no hardware effect in this version [rdm.asm:SelectMemoryBank]

## Side Effects
- Writes UART via SBUF (`SCON`=mode 1, `TMOD`, `TH1`, `PCON` double-baud, `TCON`) [rdm.asm:PowerOnInit] [rdm.asm:PutChar]
- Drives external address latches with `MOVX` writes and reads data via `MOVX` [rdm.asm:UpdateAddrPorts] [rdm.asm:GetRamData]

## Verification
- Run: `1.bat` (DOS only; no automated tests; assembles `rdm.asm` with ASM51 for an 8051 and converts HEX to BIN)
