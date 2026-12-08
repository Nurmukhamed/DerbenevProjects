# termmt

## Overview
termmt is a digital thermometer on a PIC16F628 using a Dallas DS1820 sensor, with a four-digit static (multiplexed) seven-segment LED display (`file_id.diz`, `rev.txt` 2003-0324 "looks ok"). The entry source is `current/termmt.asm`. `bak/030323a/` and `bak/030324a/` contain earlier copies. Build outputs (`.LST`, `.COD`, `.HEX`, `.ERR`) and the project file `termmt.pjt` are present.

## Interface
- Target MCU: PIC16F628, 4 MHz [current/termmt.asm:LIST P=16F628] [current/termmt.asm:CLOCK]
- Config: `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF` [current/termmt.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; interrupt vector 0004h goes to `IntHandle`, which clears INTCON [current/termmt.asm:Start] [current/termmt.asm:IntHandle]
- Main loop: `MainCycle` calls `NEWTEMP`, then `ShowTemperature` and `UpdateScreen` [current/termmt.asm:MainCycle]
- `NEWTEMP` returns W=0 when new data was read, W<>0 if not ready or on error; results go to `DSSIGN` and `DSMAG` [current/termmt.asm:NEWTEMP] [current/ram.asm:DSMAG]
- DS1820 routines: `DSRESET`, `DSTX8`, `DSRX8` [current/termmt.asm:DSRESET] [current/termmt.asm:DSRX8]
- Display: `ShowTemperature`, `UpdateScreen`, `GetLED_Digit` (common anode, `COMMON_ANODE` branch) [current/termmt.asm:ShowTemperature] [current/termmt.asm:GetLED_Digit]
- Pins: PORTA bits 0-3 digit selects, PORTA bit 4 DS1820 data (in/out); PORTB bits 0-7 segments A-H [current/pins.asm:_Select0] [current/pins.asm:_DS1820] [current/pins.asm:_SegA]
- Display format per `rev.txt`: -55 shows LLLo, 125 shows HHHo, 0..9 shows n.no [rev.txt]

## Invariants
- `_SetTimeout` = D'3500' between readings; the comment says D'700' is the minimum for the DS1820 to be ready [current/termmt.asm:_SetTimeout]
- DS1820 timing is done with `PAUSE` macro delays: 600 us reset low, then a wait of 65 us before sampling [current/termmt.asm:DSRESET]
- The DS1820 data line is switched through TRISA in the `DQLOW` and `DQHIZ` macros [current/termmt.asm:DQLOW] [current/termmt.asm:DQHIZ]
- A sign byte other than 0x00 or 0xFF is treated as an error [current/termmt.asm:GETEMP] [current/termmt.asm:BADTMP]
- The `Bin2BCD` lookup table must not cross a 256-word page; the source has a `#if (Bin2BCD_Table>>8)!=(Bin2BCD_TableEnd>>8)` check [current/termmt.asm:Bin2BCD_Table]
- The comparators are turned off in `PowerOnInit` and the watchdog is cleared in `MainCycle` [current/termmt.asm:PowerOnInit] [current/termmt.asm:MainCycle]
- RAM starts at 0x20 [current/ram.asm:BASERAM]

## Side Effects
- Sends DS1820 commands 0xCC (skip ROM), 0xBE (read scratchpad) and 0x44 (start convert) over the one-wire line on PORTA bit 4 [current/termmt.asm:GETEMP]
- Writes PORTB segments and PORTA digit selects through `UpdatePortA` and `UpdatePortB` [current/termmt.asm:UpdatePortA] [current/termmt.asm:UpdatePortB]
- Sets `CMCON` and the TRIS registers in `PowerOnInit` [current/termmt.asm:PowerOnInit]

## Verification
- Run: `(no automated tests)` assemble `current/termmt.asm` with MPASM/MPLAB for PIC16F628 (project file `current/termmt.pjt`)
