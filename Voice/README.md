# Voice

## Overview
Not a PIC project. `V64.ASM` is a Z80 disassembly (about 7800 lines, reset at `ORG 0000H`) of a voice/sound device ROM, apparently derived from the ROM images `V040A.bin`, `V040A1.bin`, `V040B.bin`, `V040C.bin` and `V64.bin`; the folder also has `ROMS.ARJ`, `arj.exe` and `Z80DIS.COM` (disassembler tool). `Test/` holds a small Delphi 3/4 tool (`Project1.dpr`, `Unit1.pas`, `Unit2.pas`, dated snapshot `Test/Bak/981019A/`) that reads `source.txt` byte by byte and writes `results.txt` with the sign and absolute difference of consecutive samples (an audio-delta analysis). No schematic or documentation is present.

## Interface
- Z80 entry at `D_0000`: `DI`, `IM1`, then `LD SP,2700H` [V64.ASM:D_0000]
- RAM variables are given as symbolic addresses such as `D_2100`, `D_2110`, `D_2290` (area 0x2100..0x3EF5) [V64.ASM:D_2100] [V64.ASM:D_3EF5]
- I/O ports used with `OUT`/`IN`: 0xC0..0xC3 (the control writes 0x82 to port 0xC3 at start-up), 0xB0 (input), 0x70 (output) [V64.ASM:A_0019]
- Delphi tool: `TForm1.Button1Click` converts `source.txt` to `results.txt` [Test/Unit1.pas:TForm1.Button1Click]
- ROM image files: `V040A.bin`, `V040A1.bin`, `V040B.bin`, `V040C.bin`, `V64.bin` (binary data, not parsed here)

## Invariants
- Stack pointer is initialised to 0x2700 at reset [V64.ASM:D_0000]
- Disassembly contains raw `.DB` bytes for undocumented IX-half-register opcodes (`0DDH, 2EH`...) [V64.ASM:D_0000]
- Delphi tool uses fixed file names `source.txt` and `results.txt` in the working directory [Test/Unit1.pas:TForm1.FormActivate]

## Side Effects
- Firmware writes ports 0xC0-0xC3 and 0x70 and reads 0xC1 and 0xB0 [V64.ASM:A_0019]
- Delphi tool rewrites `results.txt` and reads `source.txt` [Test/Unit1.pas:TForm1.FormActivate]

## Verification
- Run: none (no automated tests; reassemble `V64.ASM` with a Z80 assembler to compare against `V64.bin`, and build `Test/Project1.dpr` with Delphi)
