# L

## Overview
Collection of about 25 independent legacy embedded sub-projects (2002-2008, plus hardware-only folders), mostly Microchip PIC firmware in MPASM with a `current/` working copy and dated `bak/` snapshots next to schematics (`sch/`, `.SCH`), PCB layouts (`.pcb`/`.PCB`), BOMs and photos. There is no single entry point: each sub-project has its own main `.asm` (usually `current/<name>.asm`, with `ram.asm`, `pins.asm`, `const.asm` includes). Large ones are `PBXXFR` (PBX-related interface device, PIC16F877A), `ASSY` (PIC18F452), `Aircond1` (air-conditioner IR controller), `TS_x8` (8-channel thermometer), `Logterm` (PIC18F252 temperature logging terminal) and `CCNTR` (visitor counter). Sub-folders are described as plain text; none has its own contract.

## Interface
- `AIRCOND/LCU/current/lcu.asm` — PIC16F819 sample skeleton ("Sample PIC16F819"); `AIRCOND/sch/` schematics [AIRCOND/LCU/current/lcu.asm:LIST]
- `Aircond1/` — "FantAsia AIR conditioner controller" (2004-11-01), PIC16F819, 4 MHz XT, WDT on; IR code length `_CodeLengthInBits` = 48; main in `Aircond1/main/current/aircond1.asm`; also `Data/`, `docs/`, `Lib/`, `PCB/`, `PS/`, `sch/` [Aircond1/main/current/aircond1.asm:_CodeLengthInBits] [Aircond1/main/current/aircond1.asm:__CONFIG]
- `ARH700x2/` — JPG/DOC files only (no source)
- `ASSY/` — PIC18F452 at 7.3728 MHz, version string "2005-04" (2005-04-14, in progress), sensor-scanning board with decoders; notes record a schematic error (decoder enable inputs must be active LOW, boards to be redone) [ASSY/current/assy.asm:CLOCK] [ASSY/current/assy.asm:VERSION_STRING01] [ASSY/notes.txt]
- `CCNTR/` — shop visitor counter, PIC16F628A at 7.3728 MHz (2006-10-05a) [CCNTR/current/ccntr.asm:CLOCK] [CCNTR/file_id.diz]
- `DC-DC/`, `Panel64/`, `PERCo/`, `PS_14V/`, `Ruslan/`, `Vasilich/`, `Weller/`, `POST_LPT/`, `ARH700x2/` — hardware/documentation only (PCB, SCH, PDF, JPG, XLS); `POST_LPT` is a PC parallel-port POST-code hex display [POST_LPT/file_id.diz]
- `Logterm/` — PIC18F252 at 7.3728 MHz, HS osc, terminal + EEPROM logging of temperature (2006-02-09) [Logterm/current/logterm.asm:CLOCK] [Logterm/current/logterm.asm:CONFIG]
- `Logycom1/`, `Logycom2/` — programmable countdown timers (PIC16F628, 20 MHz HS, `CLOCK_Freq` = 20 MHz/4); Logycom1: start on logic 1, load output logic 1; Logycom2: three load outputs [Logycom1/current/logycom1.asm:CLOCK_Freq] [Logycom1/file_id.diz] [Logycom2/file_id.diz]
- `Mayak/` — PIC12F675 beacon, PWM ramp 0..100 % over ~5 s, on 1 s, off 10 s (2003-05-16) [Mayak/current/mayak.asm:CLOCK] [Mayak/file_id.diz]
- `Pavel001/`, `Pavel002/` — PIC16F628 at 9.216 MHz, COM interface 9600 8N1 with AT-style commands `AT`, `ATR`, `ATWnn`, `ATV`; Pavel002 adds voltage measurement [Pavel001/current/pavel001.asm:CLOCK] [Pavel001/file_id.diz]
- `Pavel003/` — PIC16F870 at 4 MHz, seconds countdown timer with 3 digits and 2 load outputs (2004-05-26) [Pavel003/Current/pavel003.asm:CLOCK] [Pavel003/file_id.diz]
- `PBXXFR/` — PBX interface device, PIC16F877A at 11.0592 MHz, terminal test menu, EEPROM parameters, ADC; main `PBXXFR/current/pbxxfr.asm`; `busy_det/current/busydet.asm` is a PIC12F629 busy-tone detector [PBXXFR/current/pbxxfr.asm:CLOCK] [PBXXFR/busy_det/current/busydet.asm:LIST]
- `PBXXFR1/` — follow-up at 7.3728 MHz (2006-01-10) with `f452temp.asm` PIC18F452 template [PBXXFR1/current/pbxxfr1.asm:CLOCK] [PBXXFR1/current/f452temp.asm:LIST]
- `Tahir/` — firmware images `m27c1001_v1_04_apollo.bin`, `m28w160cb_EZ.bin`, tar `TS12EZ.tar` and GIFs; no source
- `TS_x8/` — 8-channel digital thermometer on DS18S20 sensors, PIC16F648A at 7.3728 MHz, output to PC at 9600-8-N-1 (2005-04-08) [TS_x8/current/ts_x8.asm:CLOCK] [TS_x8/file_id.diz]

## Invariants
- Each sub-project pins its own timing constant, e.g. `CLOCK D'7372800'` (ASSY, CCNTR, Logterm, PBXXFR1, TS_x8), `D'4000000'` (Aircond1, Mayak, Pavel003), `D'9216000'` (Pavel001/002), `D'11059200'` (PBXXFR) [ASSY/current/assy.asm:CLOCK] [Aircond1/main/current/aircond1.asm:CLOCK] [Pavel001/current/pavel001.asm:CLOCK] [PBXXFR/current/pbxxfr.asm:CLOCK]
- PIC18 sub-projects use 4-byte `GOTO` table entries (`_NEXT_CMD 4`) for computed jumps [Logterm/current/logterm.asm:_NEXT_CMD]
- `current/` is the live copy; `bak/<yymmdd><letter>/` hold earlier near-identical versions.
- Per-sub-project invariants are not repeated here.

## Side Effects
- None at collection level; each sub-project drives its own board (see its `current/*.asm`). Examples: Logycom1 drives a load output from its countdown [Logycom1/file_id.diz]; Mayak PWM-drives a beacon [Mayak/file_id.diz]; TS_x8 sends temperature data to a PC serial port [TS_x8/file_id.diz].

## Verification
- Run: `mpasmx /p<MCU> <sub-project>/current/<name>.asm` (no automated tests; assemble each main `.asm` with MPASM/MPLAB for its MCU, for example `PBXXFR/current/pbxxfr.asm` for PIC16F877A)
