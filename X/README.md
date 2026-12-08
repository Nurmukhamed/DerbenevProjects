# X

## Overview
X is a collection of unrelated small and mid-size embedded sub-projects (about 3300 files, 2450 `.asm`), mostly Microchip PIC assembly from 2003-2010 with schematics (`.sch`, `.pcb`), documents and build outputs. The largest is `MD2/` (2293 files, mostly dated backups), a PIC18F6722 "mediator level-2" serial-to-modem gateway. The other sub-projects are individually small. Only the sub-project entry points and headers were sampled; there is no single entry point for `X`. Loose files in the root are Word documents, archives (`Sleep10.rar`, `VPR.rar`) and `.wbk` backups.

## Interface
- `MD2/` — PIC18F6722 (`LIST P=18F6722`), clock 11.0592 MHz x4 with HSPLL (`CLOCK` = D'11059200'*d'4'), entry `MD2/current/md2.asm` (version string "2007-1010a", 6042 lines), with a bootloader below 0x2000 (`BOOTLOADER_SIZE`) and an application start at `Start_0x2000` [MD2/current/md2.asm:CLOCK] [MD2/current/md2.asm:BOOTLOADER_SIZE] [MD2/current/md2.asm:Start_0x2000]
  - Vectors: reset 0x0000 `GOTO StartBoot`; 0x0008 and 0x0018 forward to `Start_0x2000+_NEXT_CMD` and `+_NEXT_CMD*2`; fixed entry 0x0100 `GOTO UpdateX_Entry` ("DO NOT modify this address location") [MD2/current/md2.asm:StartBoot] [MD2/current/md2.asm:L0x0100] [MD2/current/bldr.asm:UpdateX_Entry]
  - Main loops: `MainStart`, `MainLoopModemModeLoop` (`ProcessStatusLED`, `SensorTestModemMode`, `ModemProcess`, jump to `EnterConfigMode`) and `MainLoopLocalModeLoop` (`LocalProcess`) [MD2/current/md2.asm:MainStart] [MD2/current/md2.asm:MainLoopModemModeLoop] [MD2/current/md2.asm:MainLoopLocalModeLoop]
  - Serial ports: `InitSerial1`, `InitSerial2`; modem driver `SLM24_P.asm` for SLM24xx; `xmodem.asm` for remote flash updates; command parser `cmd_parser.asm`, `term1.asm` [MD2/current/serial_1.asm:InitSerial1] [MD2/current/mdm_proc.asm:ModemProcess]
  - Internal EEPROM map: checksum word 0x0000 (`_EEi_ChecksumValue` = 0x5AA5), `_EEi_SYSTEM_PASSWORD` 0x0008, `_EEi_SITE_ID` 0x0010, `_EEi_CONFIG_PASSWORD` 0x0040, `_EEi_MODEM_INIT_STRING` 0x0050, `_EEi_DIALOUT_STRING` 0x0070, sensor ids from `_EEi_SENSOR_ID01` 0x0100 [MD2/current/eei_map.asm:_EEi_ChecksumValue] [MD2/current/eei_map.asm:_EEi_MODEM_INIT_STRING] [MD2/current/eei_map.asm:_EEi_SENSOR_ID01]
  - Pins: SRAM data on PORTB, SRAM control on PORTC, serial 1 TX/RX on RC6/RC7, input register select `_IN_RG_A0..2` and `_OUT_RG_EN` on PORTD, SRAM address on PORTE and PORTF, modem CS/RD on PORTG [MD2/current/pins.asm:_SRAM_D0] [MD2/current/pins.asm:_IN_RG_A0] [MD2/current/pins.asm:_NOT_MODEM_CS]
  - Change log: `MD2/rev.txt` (hardware) and `MD2/sw_rev.txt` (software, 2006-03 to 2007-10); docs in `MD2/doc/`, datasheets in `MD2/ds/`, schematics and PCB zips in `MD2/sch/`, `MD2/pcb/`
- `Lnchk02/` — PIC18F252, 11.0592 MHz (2004-0713), entry `Lnchk02/current/lnchk02.asm` [Lnchk02/current/lnchk02.asm:CLOCK]
- `Lnchk03/` — PIC18F6720, 7.3728 MHz (2005-0530), entry `Lnchk03/current/lnchk03.asm`; `Lnchk03d/` holds the MD2 draft hardware files (schematics/PCB only, `file_id.diz`: "MD2 - draft version") [Lnchk03/current/lnchk03.asm:CLOCK]
- `NiMH_X2/` and `NiMH_X6/` — PIC16F819 Ni-MH battery chargers (2xAA and 6-cell variants), 4 MHz internal RC, entries `NiMH_X2/current/nimh_x2.asm` and `NiMH_X6/current/nimh_x6.asm`; the X2 header defines `TEST` (disables charge termination checking) and `ENABLE_LOGS` [NiMH_X2/current/nimh_x2.asm:TEST] [NiMH_X2/current/nimh_x2.asm:ENABLE_LOGS]
- `DISABLK/` — PIC12F629 at 32768 Hz (LP oscillator), blocks unexpected caller-ID data for about 800 ms after off-hook; pins `_ActLED`, `_Block`, `_LineState`; `file_id.diz` and `rev.txt` note it did not work on a real line [DISABLK/current/disablk.asm:CLOCK] [DISABLK/current/pins.asm:_Block]; `_deleteme/DisaBlk1/` is an older copy
- `AutoOn/` — PIC12F675 at 4 MHz (2005-0221, "in progress"), entry `AutoOn/current/autoon.asm` [AutoOn/current/autoon.asm:Start]
- `Sleep10/` — PIC10F200 sleep/wake demo (2010), validates a 0x55AA checksum then goes to sleep, entry `Sleep10/current/sleep10.asm` [Sleep10/current/sleep10.asm:_ChecksumValue]
- `paradox1/` — PIC16F628A at 16 MHz skeleton for a security panel with RS485 (`file_id.diz`), entry `paradox1/current/paradox1.asm`; `MainCycle` only clears the watchdog [paradox1/current/paradox1.asm:MainCycle]
- `SIM/` — GSM SIM card emulation experiments: `SIM/silver/current/Gsm_sim2.asm` (PIC16F876, based on a third-party "GSM a38 Silver Wafer card" source) and `SIM/EMU601RE/current/emu601re.asm` (a disassembly listing, 483 KB); PCB files `01.PCB`..`04.PCB` [SIM/silver/current/Gsm_sim2.asm:LIST P=16F876]
- Hardware or document only: `ABC/` (`file_id.diz` brief for a talking-alphabet device on ISD2516/2532), `NKP2PBX/` (SCH, PCB), `LOCK_ID/` (Wiegand/pinout PDFs), `TCTL/` (diagram image), `TST_C5/` (Word notes), `X_ANS/` (todo document), `docs/` (CDMA gateway and SIM documents)
- Near-identical versions: each sub-project keeps dated copies under `bak/` or `_bak/`; the `MD2/bak/` tree alone holds dozens of snapshots (050821A to 071010a) of the same sources

## Invariants
- `MD2` accepts only two clock values (`D'11059200'` HS or x4 HSPLL); any other value hits `ERROR "Unsupported clock value"` [MD2/current/md2.asm:CLOCK]
- The bootloader must fit below `BOOTLOADER_SIZE`; the build errors with "Bootloader is too big" otherwise [MD2/current/md2.asm:BOOTLOADER_SIZE]
- `MD2` has WDT disabled in `CONFIG` yet the main loops execute `CLRWDT`; `CONFIG STVREN=OFF` [MD2/current/md2.asm:MainLoopModemModeLoop]
- The `MD2` EEPROM image is valid only when the word at 0x0000 equals 0x5AA5 [MD2/current/eei_map.asm:_EEi_ChecksumValue]
- `MD2/sw_rev.txt` records that the bootloader enters Xmodem mode on detecting 50 consecutive `~` characters, from SERIAL1 or from the modem [MD2/sw_rev.txt]
- `MD2` hardware notes require a resistor from the modem AOUT/INT# pin to ground to select parallel mode (see `MD2/rev.txt`, 2005-0821)
- `MD2` PCB note: the ICSP connector must be disconnected for normal operation (`MD2/rev.txt`)
- `Sleep10` compares `ChecksumValueH` and `ChecksumValueL` with `_ChecksumValue` = 0x55AA at `Start` and rewrites them on mismatch before sleeping [Sleep10/current/sleep10.asm:_ChecksumValue] [Sleep10/current/sleep10.asm:ChecksumError]
- `DISABLK` runs from a 32768 Hz LP crystal (`CLOCK` = D'32768') [DISABLK/current/disablk.asm:CLOCK]

## Side Effects
- `MD2` drives an external parallel SRAM through ports B, C, E and F, controls input and output relay registers on PORTD, talks to an SLM24xx modem on a parallel bus (PORTG strobes) and two UARTs [MD2/current/pins.asm:_NOT_SRAM_WE] [MD2/current/pins.asm:_OUT_RG_EN] [MD2/current/pins.asm:_NOT_MODEM_RD]
- `MD2` reprograms its own flash through the bootloader and `UpdateX_Entry` [MD2/current/bldr.asm:UpdateX_Entry]
- `MD2` writes internal EEPROM via `IntEE_Write` [MD2/current/eei_p18.asm:IntEE_Write]
- `DISABLK` drives the line-block output pin `_Block` [DISABLK/current/pins.asm:_Block]
- `NiMH_X2` / `NiMH_X6` configure CCP1 on RB3 (`_CCP1_RB3` in `__CONFIG`) and have terminal logging via `rs232sw.asm` [NiMH_X2/current/nimh_x2.asm:__CONFIG] [NiMH_X2/current/nimh_x2.asm:ENABLE_LOGS]

## Verification
- Run: `(no automated tests)` assemble `MD2/current/md2.asm` with MPASM/MPLAB v7.50 for PIC18F6722 (project file `MD2/current/MD2.mcp`); other sub-projects have their own `current/*.pjt` or `.mcp` files
