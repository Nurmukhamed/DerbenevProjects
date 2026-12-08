# VICTORY

## Overview
Container for one sub-project, `SOLA4000/`: recovered firmware of a "SOLA4000 LED DIVE LIGHT" (per `SOLA4000/HEX_ORIG/file_id.diz`, PIC16F887 in QFN44). There is no original source: `SOLA4000/HEX_ORIG/s4000d.asm` and `SOLA4000/current/s4000a1.asm` are disassembly of `sola4000.HEX` made with HellFire v3.01.5 (Jan 2013), using raw register addresses and `L_xxxx` labels. `current/s4000a1.asm` is the working copy (reassembled for `p16f877.inc`, ~4670 lines; MPLAB project `s4000a.mcp`), `HEX_ORIG/` holds the original hex dumps and the first disassembly, `msc/PICDIS/` holds the disassembler tools (`picdis.zip`, `picdis4.zip`, `PicDis.exe`, readme). No schematics.

## Interface
- Target in disassembly: `LIST P=16f877`, `#include <p16f877.inc>` (processor/header mismatch with the real PIC16F887 per `current/s4000a1.err`) [SOLA4000/current/s4000a1.asm:LIST] [SOLA4000/current/s4000a1.err:Processor]
- Config word dump `__config 0x3fff` (commented out in current) and EEPROM image at `org 0x2100` [SOLA4000/HEX_ORIG/s4000d.asm:__config] [SOLA4000/current/s4000a1.asm:Eeprom memory dump]
- Reset at `org 0x0000`: sets PCLATH to 0 and jumps to `L_0068`; the ISR follows immediately at 0004h [SOLA4000/current/s4000a1.asm:Start address] [SOLA4000/current/s4000a1.asm:L_0026]
- ISR handles TMR0 overflow (T0IF, reload 0x3E) and USART receive (RCIF) [SOLA4000/current/s4000a1.asm:L_0029] [SOLA4000/current/s4000a1.asm:L_0047]
- Notable sub-folders: `SOLA4000/current/` working disassembly, `SOLA4000/HEX_ORIG/` original HEX plus `sola4000_r01.HEX`, `SOLA4000/msc/PICDIS/` disassembler.

## Invariants
- ISR context save uses RAM 0x7C (W), 0x7D (STATUS), 0x7E (FSR), 0x7F (PCLATH) [SOLA4000/current/s4000a1.asm:L_0026]
- EEPROM word 0x2100.. begins with `FF FF FF FF E8 35 00 00` and is otherwise 0xFF [SOLA4000/current/s4000a1.asm:Eeprom memory dump]
- Assembler warnings: page-boundary crossing and non-bank-0 operands need manual page/bank bits [SOLA4000/current/s4000a1.err:Message[306]]
- Symbolic names are absent; behaviour beyond the above has not been verified

## Side Effects
- Toggles TRISD bits 0 and 1 at run time [SOLA4000/current/s4000a1.asm:TRISD]
- Uses TMR0 interrupt and USART RX (RCSTA/RCREG) [SOLA4000/current/s4000a1.asm:L_0029]

## Verification
- Run: `mpasmx /p16F877 SOLA4000/current/s4000a1.asm` (no automated tests; assemble `SOLA4000/current/s4000a1.asm` with MPASM/MPLAB, compare output against `SOLA4000/HEX_ORIG/sola4000.HEX`)
